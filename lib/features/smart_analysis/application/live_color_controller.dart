import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/ai/offline/light_correction.dart';
import '../../../core/ai/offline/live_color_stabilizer.dart';
import '../../../core/ai/offline/live_frame.dart';
import '../../../core/ai/offline/live_target.dart';
import '../../../core/device/camera_service.dart';

/// สถานะของโหมดสีสด
enum LiveColorStatus {
  /// ไม่ได้ส่งเฟรม (ปิดอยู่ หรือหยุดชั่วคราว เช่น ระหว่างถ่ายภาพ)
  idle,

  /// กำลังเริ่มสตรีมเฟรม
  starting,

  /// กำลังวิเคราะห์เฟรม
  running,

  /// เครื่องนี้ส่งเฟรมภาพสดไม่ได้ (หน้ากล้องยังถ่ายภาพได้ตามปกติ)
  unavailable,
}

@immutable
class LiveColorState {
  const LiveColorState(this.status, [this.match, this.mixed = false]);

  static const idle = LiveColorState(LiveColorStatus.idle);

  final LiveColorStatus status;

  /// ผลสีที่นิ่งแล้ว (null = ยังไม่มีผล)
  final ColorMatch? match;

  /// กรอบวัดปนหลายสีต่อเนื่อง (ควรแนะนำให้ซูมเข้า หรือแตะให้ตรงวัตถุ)
  final bool mixed;
}

/// ค่าปรับแต่งโหมดสีสด (เทสต์ override ให้ไม่จำกัดอัตราเฟรมได้)
@immutable
class LiveColorConfig {
  const LiveColorConfig({
    this.minFrameInterval = liveMinFrameInterval,
    this.emaAlpha = liveEmaAlpha,
    this.stableSamples = liveStableSamples,
    this.snapDistance = liveSnapDistance,
  });

  final Duration minFrameInterval;
  final double emaAlpha;
  final int stableSamples;
  final double snapDistance;
}

final liveColorConfigProvider = Provider<LiveColorConfig>(
  (ref) => const LiveColorConfig(),
);

/// รับเฟรมภาพสดจากกล้อง → วัดสีเด่นในกรอบที่จุดเล็ง → ทำให้นิ่ง → แจ้ง UI
/// เฉพาะเมื่อชื่อสีที่แสดงเปลี่ยน (ไม่ rebuild ทุกเฟรม)
///
/// ผู้ใช้ย้ายจุดเล็งได้ ([moveTo]) เลือกขนาดกรอบได้ ([sampleSize])
/// และกรอบย่อตามระดับซูม ([zoom]) ค่าทั้งหมดใช้กับเฟรมถัดไปทันที ไม่ต้องเริ่มสตรีมใหม่
///
/// อ่านค่าสีจากเฟรมเท่านั้น ไม่แก้พิกเซลใด ๆ และไม่ส่งภาพออกนอกเครื่อง
class LiveColorController extends ValueNotifier<LiveColorState> {
  LiveColorController({
    required ColorClassifier classifier,
    LiveColorConfig config = const LiveColorConfig(),
    Duration Function()? now,
  }) : _throttle = FrameThrottle(
         minInterval: config.minFrameInterval,
         now: now,
       ),
       super(LiveColorState.idle) {
    _stabilizer = LiveColorStabilizer(
      (rgb) => classifier.classify(rgb, light: _light.correction),
      alpha: config.emaAlpha,
      requiredStreak: config.stableSamples,
      snapDistance: config.snapDistance,
    );
  }

  final FrameThrottle _throttle;
  late final LiveColorStabilizer _stabilizer;
  final LiveBoxSampler _sampler = LiveBoxSampler();
  final LiveConsistencyMonitor _consistency = LiveConsistencyMonitor();

  /// จุดเล็งบนภาพตั้งตรง (สัดส่วน 0..1) ค่าเริ่มต้นกลางภาพ
  double _fx = 0.5, _fy = 0.5;
  double get pointX => _fx;
  double get pointY => _fy;
  bool get isCentered => _fx == 0.5 && _fy == 0.5;

  /// ขนาดกรอบที่ผู้ใช้เลือก
  LiveSampleSize sampleSize = LiveSampleSize.medium;

  LightType _light = LightType.normal;

  /// ชนิดแสงที่ใช้ชดเชยตอนหาชื่อสี (ค่าที่วัดและภาพสดบนจอไม่เปลี่ยน)
  LightType get light => _light;
  set light(LightType type) {
    if (type == _light) return;
    _light = type;
    // ชื่อเดิมคิดจากแสงแบบเก่า ให้เฟรมถัดไปเรียกชื่อใหม่ทันที
    _stabilizer.reset();
  }

  /// ระดับซูมปัจจุบันของกล้อง (กรอบย่อตามซูม)
  double zoom = 1;

  /// ด้านของกรอบที่ใช้วัดจริง (สัดส่วนของด้านสั้นของเฟรม)
  double get sampleFraction => effectiveSampleFraction(sampleSize, zoom);

  /// ย้ายจุดเล็งไปที่ ([fx], [fy]) บนภาพตั้งตรง: ล้างค่าเฉลี่ยเดิม
  /// เพื่อให้สีของจุดใหม่ขึ้นทันทีในเฟรมถัดไป (ชื่อสีเดิมยังแสดงจนกว่าจะได้ผลใหม่)
  void moveTo(double fx, double fy) {
    final x = fx.clamp(0.0, 1.0), y = fy.clamp(0.0, 1.0);
    if (x == _fx && y == _fy) return;
    _fx = x;
    _fy = y;
    _stabilizer.reset();
    _consistency.reset();
    if (value.mixed) _set(LiveColorState(value.status, value.match));
  }

  /// กลับไปจุดกลางภาพ
  void resetPoint() => moveTo(0.5, 0.5);

  CameraService? _camera;

  /// เลขรอบการสตรีม เฟรมจากรอบเก่า (หลังหยุดแล้ว) จะถูกทิ้ง
  int _generation = 0;
  bool _disposed = false;

  /// จำนวนเฟรมที่ถูกวิเคราะห์จริง (สำหรับเทสต์)
  int processedFrames = 0;

  bool get isStreaming =>
      value.status == LiveColorStatus.running ||
      value.status == LiveColorStatus.starting;

  void _set(LiveColorState s) {
    if (!_disposed) value = s;
  }

  /// เริ่มสตรีมเฟรมจาก [camera] (ไม่ทำอะไรถ้ากำลังสตรีมจากกล้องตัวนี้อยู่แล้ว)
  Future<void> start(CameraService camera) async {
    if (_disposed) return;
    if (identical(camera, _camera) && isStreaming) return;
    if (_camera != null) await stop();
    if (!camera.isReady || !camera.supportsLiveFrames) {
      _set(const LiveColorState(LiveColorStatus.unavailable));
      return;
    }
    final generation = ++_generation;
    _camera = camera;
    _stabilizer.reset();
    _consistency.reset();
    _throttle.reset();
    _set(const LiveColorState(LiveColorStatus.starting));
    try {
      await camera.startLiveFrames((frame) => _onFrame(generation, frame));
      if (generation == _generation) {
        _set(LiveColorState(LiveColorStatus.running, _stabilizer.stable));
      } else if (!identical(camera, _camera)) {
        // ถูกหยุดระหว่างกำลังเริ่ม: ปิดสตรีมที่เพิ่งเปิดขึ้นมา
        await camera.stopLiveFrames().catchError((Object _) {});
      }
    } on Object {
      if (generation == _generation) {
        _camera = null;
        _set(const LiveColorState(LiveColorStatus.unavailable));
      }
    }
  }

  /// หยุดสตรีมเฟรมและล้างผล (เรียกซ้ำได้)
  Future<void> stop() async {
    _generation++;
    final camera = _camera;
    _camera = null;
    _stabilizer.reset();
    _consistency.reset();
    _throttle.reset();
    if (value.status != LiveColorStatus.unavailable) {
      _set(LiveColorState.idle);
    }
    if (camera == null) return;
    try {
      await camera.stopLiveFrames();
    } on Object {
      // กล้องอาจถูกปิดไปแล้ว
    }
  }

  void _onFrame(int generation, LiveFrame frame) {
    if (_disposed || generation != _generation) return;
    if (!_throttle.tryBegin()) return;
    try {
      // อ่านเฉพาะกรอบเล็ก ๆ (ไม่เกิน ~4,000 จุด) ด้วยบัฟเฟอร์เดิม จึงทำในเธรดหลักได้ทันที
      // (ถูกกว่าการคัดลอกเฟรมไป isolate อื่น)
      final box = _sampler.sample(
        frame,
        fx: _fx,
        fy: _fy,
        fraction: sampleFraction,
      );
      if (box == null) return;
      processedFrames++;
      final mixedChanged = _consistency.add(box.consistency);
      if (_stabilizer.add(box.rgb) ||
          mixedChanged ||
          value.status == LiveColorStatus.starting) {
        _set(
          LiveColorState(
            LiveColorStatus.running,
            _stabilizer.stable,
            _consistency.mixed,
          ),
        );
      }
    } on Object {
      // เฟรมเสีย: ข้ามไป
    } finally {
      _throttle.end();
    }
  }

  @override
  void dispose() {
    _generation++;
    final camera = _camera;
    _camera = null;
    _disposed = true;
    camera?.stopLiveFrames().catchError((Object _) {});
    super.dispose();
  }
}
