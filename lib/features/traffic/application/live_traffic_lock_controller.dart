import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/live_color_stabilizer.dart' show FrameThrottle;
import '../../../core/ai/offline/live_frame.dart';
import '../../../core/device/camera_service.dart';
import '../../../core/device/live_frame_feature.dart';
import 'traffic_light_model.dart';
import 'traffic_lock_tracker.dart';
import 'traffic_signal_classifier.dart';

/// สถานะของการล็อกไฟจราจรแบบสด
enum LiveTrafficLockStatus {
  /// ไม่ได้รับเฟรม (ปิดอยู่ หรือหยุดชั่วคราว)
  idle,
  starting,
  running,

  /// เครื่องนี้ส่งเฟรมภาพสดไม่ได้ หรือโหลดโมเดลไม่ได้
  unavailable,
}

@immutable
class LiveTrafficLockState {
  const LiveTrafficLockState(
    this.status, {
    this.lock = TrafficLockState.searching,
    this.lockCount = 0,
    this.announceCount = 0,
    this.announced,
  });

  static const idle = LiveTrafficLockState(LiveTrafficLockStatus.idle);

  final LiveTrafficLockStatus status;
  final TrafficLockState lock;

  /// เพิ่มขึ้นทุกครั้งที่ล็อกเป้าใหม่/เปลี่ยนสี (UI ใช้สั่นเบา ๆ ครั้งเดียว)
  final int lockCount;

  /// เพิ่มขึ้นทุกครั้งที่ควรประกาศด้วยเสียง ([announced] คือสีที่ต้องพูด)
  final int announceCount;
  final TrafficSignal? announced;

  @override
  bool operator ==(Object other) =>
      other is LiveTrafficLockState &&
      other.status == status &&
      other.lock == lock &&
      other.lockCount == lockCount &&
      other.announceCount == announceCount &&
      other.announced == announced;

  @override
  int get hashCode =>
      Object.hash(status, lock, lockCount, announceCount, announced);
}

final trafficLockConfigProvider = Provider<TrafficLockConfig>(
  (ref) => const TrafficLockConfig(),
);

/// รันโมเดลไฟจราจรบนเฟรมภาพสด (จำกัดอัตรา ทิ้งเฟรมที่มาระหว่างประมวลผล ไม่ต่อคิว)
/// ตรวจซ้ำด้วยตัววิเคราะห์สีเดิมในกรอบเล็งของเฟรมเดียวกัน แล้วส่งให้
/// [TrafficLockTracker] ตัดสินว่าล็อก/ปลดล็อก/ประกาศ
///
/// อ่านเฟรมอย่างเดียว ไม่แก้พิกเซล และไม่ส่งภาพออกนอกเครื่อง
class LiveTrafficLockController extends ValueNotifier<LiveTrafficLockState>
    implements LiveFrameFeature {
  LiveTrafficLockController({
    required this._loadModel,
    this._classifier = const TrafficSignalClassifier(),
    TrafficLockConfig config = const TrafficLockConfig(),
    Duration Function()? now,
  }) : _now = now ?? _stopwatchClock(),
       _tracker = TrafficLockTracker(config),
       super(LiveTrafficLockState.idle) {
    _throttle = FrameThrottle(minInterval: config.minFrameInterval, now: _now);
  }

  static Duration Function() _stopwatchClock() {
    final sw = Stopwatch()..start();
    return () => sw.elapsed;
  }

  final Future<TrafficLightModel?> Function() _loadModel;
  final TrafficSignalClassifier _classifier;
  final Duration Function() _now;
  final TrafficLockTracker _tracker;
  late final FrameThrottle _throttle;

  TrafficLightModel? _model;
  CameraService? _camera;
  int _generation = 0;
  bool _disposed = false;

  /// จำนวนเฟรมที่รันโมเดลจริง (สำหรับเทสต์)
  int processedFrames = 0;

  bool get isStreaming =>
      value.status == LiveTrafficLockStatus.running ||
      value.status == LiveTrafficLockStatus.starting;

  void _set(LiveTrafficLockState s) {
    if (!_disposed && s != value) value = s;
  }

  @override
  Future<void> start(CameraService camera) async {
    if (_disposed) return;
    if (identical(camera, _camera) && isStreaming) return;
    if (_camera != null) await stop();
    final generation = ++_generation;
    _set(const LiveTrafficLockState(LiveTrafficLockStatus.starting));
    _model ??= await _loadModel().catchError((Object _) => null);
    if (_disposed || generation != _generation) return;
    if (_model == null || !camera.isReady || !camera.supportsLiveFrames) {
      _set(const LiveTrafficLockState(LiveTrafficLockStatus.unavailable));
      return;
    }
    _camera = camera;
    _tracker.reset();
    _throttle.reset();
    try {
      await camera.startLiveFrames((frame) => _onFrame(generation, frame));
      if (generation == _generation) {
        _set(const LiveTrafficLockState(LiveTrafficLockStatus.running));
      } else if (!identical(camera, _camera)) {
        await camera.stopLiveFrames().catchError((Object _) {});
      }
    } on Object {
      if (generation == _generation) {
        _camera = null;
        _set(const LiveTrafficLockState(LiveTrafficLockStatus.unavailable));
      }
    }
  }

  @override
  Future<void> stop() async {
    _generation++;
    final camera = _camera;
    _camera = null;
    _tracker.reset();
    _throttle.reset();
    if (value.status != LiveTrafficLockStatus.unavailable) {
      _set(LiveTrafficLockState.idle);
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
    final model = _model;
    if (model == null || !_throttle.tryBegin()) return;
    try {
      final image = liveFrameToImage(
        frame,
        size: TrafficLightModelRunner.inputSize,
      );
      if (image == null) return;
      final result = TrafficLightModelRunner.run(model, image);
      // ตรวจซ้ำด้วยตัววิเคราะห์สีเดิม ในกรอบเล็งกลางภาพของเฟรมเดียวกัน
      final check = _classifier.classify(image);
      processedFrames++;
      final update = _tracker.update(
        TrafficLockObservation.fromModel(result, check.signal),
        _now(),
      );
      final v = value;
      _set(
        LiveTrafficLockState(
          LiveTrafficLockStatus.running,
          lock: update.state,
          lockCount: v.lockCount + (update.newLock ? 1 : 0),
          announceCount: v.announceCount + (update.announce != null ? 1 : 0),
          announced: update.announce ?? v.announced,
        ),
      );
    } on Object {
      // เฟรมเสียหรือโมเดลรันไม่ได้: ข้ามเฟรมนี้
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
