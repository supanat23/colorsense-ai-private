import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/color_classifier.dart';
import '../../../core/ai/offline/live_color_stabilizer.dart';
import '../../../core/ai/offline/live_frame.dart';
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
  const LiveColorState(this.status, [this.match]);

  static const idle = LiveColorState(LiveColorStatus.idle);

  final LiveColorStatus status;

  /// ผลสีที่นิ่งแล้ว (null = ยังไม่มีผล)
  final ColorMatch? match;
}

/// ค่าปรับแต่งโหมดสีสด (เทสต์ override ให้ไม่จำกัดอัตราเฟรมได้)
@immutable
class LiveColorConfig {
  const LiveColorConfig({
    this.minFrameInterval = liveMinFrameInterval,
    this.emaAlpha = liveEmaAlpha,
    this.stableSamples = liveStableSamples,
    this.sampleFraction = liveSampleFraction,
    this.snapDistance = liveSnapDistance,
  });

  final Duration minFrameInterval;
  final double emaAlpha;
  final int stableSamples;
  final double sampleFraction;
  final double snapDistance;
}

final liveColorConfigProvider = Provider<LiveColorConfig>(
  (ref) => const LiveColorConfig(),
);

/// รับเฟรมภาพสดจากกล้อง → วัดสีรอบจุดเล็ง → ทำให้นิ่ง → แจ้ง UI
/// เฉพาะเมื่อชื่อสีที่แสดงเปลี่ยน (ไม่ rebuild ทุกเฟรม)
///
/// อ่านค่าสีจากเฟรมเท่านั้น ไม่แก้พิกเซลใด ๆ และไม่ส่งภาพออกนอกเครื่อง
class LiveColorController extends ValueNotifier<LiveColorState> {
  LiveColorController({
    required ColorClassifier classifier,
    LiveColorConfig config = const LiveColorConfig(),
    Duration Function()? now,
  }) : _config = config,
       _throttle = FrameThrottle(
         minInterval: config.minFrameInterval,
         now: now,
       ),
       _stabilizer = LiveColorStabilizer(
         classifier.classify,
         alpha: config.emaAlpha,
         requiredStreak: config.stableSamples,
         snapDistance: config.snapDistance,
       ),
       super(LiveColorState.idle);

  final LiveColorConfig _config;
  final FrameThrottle _throttle;
  final LiveColorStabilizer _stabilizer;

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
      // อ่านเฉพาะพื้นที่เล็ก ๆ (~2.5% ของด้านสั้น) ด้วย typed array จึงทำในเธรดหลักได้ทันที
      // (วัดได้ราว 0.1 ms ต่อเฟรม ถูกกว่าการคัดลอกเฟรมไป isolate อื่น)
      final sample = sampleLiveFrame(frame, fraction: _config.sampleFraction);
      if (sample == null) return;
      processedFrames++;
      if (_stabilizer.add(sample)) {
        _set(LiveColorState(LiveColorStatus.running, _stabilizer.stable));
      } else if (value.status == LiveColorStatus.starting) {
        _set(LiveColorState(LiveColorStatus.running, _stabilizer.stable));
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
