import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ai/offline/live_color_stabilizer.dart' show FrameThrottle;
import '../../../core/ai/offline/live_frame.dart';
import '../../../core/device/camera_service.dart';
import '../../../core/device/live_frame_feature.dart';
import 'lit_blob.dart';
import 'traffic_frame_worker.dart';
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

/// ตำแหน่งที่ไฮไลต์บนภาพสด (สัดส่วนของภาพเต็มที่ตั้งตรงแล้ว)
@immutable
class LiveTrafficTarget {
  const LiveTrafficTarget({
    required this.cx,
    required this.cy,
    required this.aspect,
    this.radius,
  });

  /// ไม่รู้ตำแหน่งดวงไฟ: ไฮไลต์ที่กรอบเล็งกลางจอ
  const LiveTrafficTarget.reticle({this.aspect = 3 / 4})
    : cx = 0.5,
      cy = 0.5,
      radius = null;

  final double cx;
  final double cy;

  /// รัศมีของดวงไฟ สัดส่วนของด้านสั้นของภาพ (null = ใช้ขนาดกรอบเล็ง)
  final double? radius;

  /// กว้าง/สูงของภาพเต็มที่ตั้งตรง (ใช้แปลงเป็นตำแหน่งบนจอแบบ cover)
  final double aspect;

  /// หาดวงไฟเจอในภาพ (false = ใช้กรอบเล็งกลางจอ ไม่เดาตำแหน่ง)
  bool get located => radius != null;

  @override
  bool operator ==(Object other) =>
      other is LiveTrafficTarget &&
      other.cx == cx &&
      other.cy == cy &&
      other.radius == radius &&
      other.aspect == aspect;

  @override
  int get hashCode => Object.hash(cx, cy, radius, aspect);
}

@immutable
class LiveTrafficLockState {
  const LiveTrafficLockState(
    this.status, {
    this.lock = TrafficLockState.searching,
    this.lockCount = 0,
    this.announceCount = 0,
    this.announced,
    this.target,
    this.zoomedIn = false,
  });

  static const idle = LiveTrafficLockState(LiveTrafficLockStatus.idle);

  final LiveTrafficLockStatus status;
  final TrafficLockState lock;

  /// เพิ่มขึ้นทุกครั้งที่ล็อกเป้าใหม่/เปลี่ยนสี (UI ใช้สั่นเบา ๆ ครั้งเดียว)
  final int lockCount;

  /// เพิ่มขึ้นทุกครั้งที่ควรประกาศด้วยเสียง ([announced] คือสีที่ต้องพูด)
  final int announceCount;
  final TrafficSignal? announced;

  /// ตำแหน่งที่ไฮไลต์ (มีเฉพาะตอนล็อกอยู่)
  final LiveTrafficTarget? target;

  /// ซูมเข้าหาเป้าที่ล็อกอยู่ (ขอซูมแล้ว และผู้ใช้ยังไม่ได้ซูมเอง)
  final bool zoomedIn;

  @override
  bool operator ==(Object other) =>
      other is LiveTrafficLockState &&
      other.status == status &&
      other.lock == lock &&
      other.lockCount == lockCount &&
      other.announceCount == announceCount &&
      other.announced == announced &&
      other.target == target &&
      other.zoomedIn == zoomedIn;

  @override
  int get hashCode => Object.hash(
    status,
    lock,
    lockCount,
    announceCount,
    announced,
    target,
    zoomedIn,
  );
}

final trafficLockConfigProvider = Provider<TrafficLockConfig>(
  (ref) => const TrafficLockConfig(),
);

/// คำนวณว่าควรซูมเข้าเท่าไร (เท่าของระดับซูมเดิม) เมื่อล็อกเป้าได้
///
/// กล้องซูมจากกลางภาพเสมอ (เลื่อนภาพไปหาดวงไฟไม่ได้) จึง:
/// - ไม่รู้ตำแหน่งดวงไฟ: ซูม [maxFactor] เข้าหากรอบเล็งกลางจอ
/// - รู้ตำแหน่ง: ซูมได้ไม่เกินระดับที่ดวงไฟยังอยู่ในจอ (ภาพสดแสดงแบบ cover
///   จอแนวตั้งเห็นภาพด้านกว้างราว 60% จึงเผื่อแกนนอนไว้มากกว่า) และไม่ให้ดวงไฟ
///   ใหญ่เกิน ~40% ของด้านสั้น
double lockZoomFactor(LiveTrafficTarget? target, {double maxFactor = 2.0}) {
  if (maxFactor <= 1) return 1;
  if (target == null || !target.located) return maxFactor;
  const halfX = 0.28, halfY = 0.44, maxRadius = 0.2;
  final r = target.radius!;
  // รัศมีเป็นสัดส่วนของด้านสั้น แปลงเป็นสัดส่วนของแต่ละแกน
  final rx = target.aspect < 1 ? r : r / target.aspect;
  final ry = target.aspect < 1 ? r * target.aspect : r;
  final dx = (target.cx - 0.5).abs() + rx;
  final dy = (target.cy - 0.5).abs() + ry;
  var f = maxFactor;
  if (dx > 0) f = math.min(f, halfX / dx);
  if (dy > 0) f = math.min(f, halfY / dy);
  if (r > 0) f = math.min(f, maxRadius / r);
  return f.clamp(1.0, maxFactor);
}

/// รันโมเดลไฟจราจรบนเฟรมภาพสด (จำกัดอัตรา ทิ้งเฟรมที่มาระหว่างประมวลผล ไม่ต่อคิว)
/// บน worker isolate ([TrafficFrameAnalyzer]) ตรวจซ้ำด้วยตัววิเคราะห์สีเดิมในกรอบเล็ง
/// ของเฟรมเดียวกัน แล้วส่งให้ [TrafficLockTracker] ตัดสินว่าล็อก/ปลดล็อก/ประกาศ
///
/// ล็อกได้: ขอให้หน้ากล้องซูมเข้าอย่างนุ่มนวล (กลางจอ หรือเท่าที่ดวงไฟที่หาเจอ
/// ยังอยู่ในจอ) และบอกตำแหน่งที่ควรไฮไลต์ ปลดล็อก: ซูมกลับระดับเดิม
/// (ยกเว้นผู้ใช้ซูมเองระหว่างนั้น)
///
/// อ่านเฟรมอย่างเดียว ไม่แก้พิกเซล และไม่ส่งภาพออกนอกเครื่อง
class LiveTrafficLockController extends ValueNotifier<LiveTrafficLockState>
    implements LiveFrameFeature {
  LiveTrafficLockController({
    required this._loadAnalyzer,
    this._config = const TrafficLockConfig(),
    Duration Function()? now,
  }) : _now = now ?? _stopwatchClock(),
       _tracker = TrafficLockTracker(_config),
       super(LiveTrafficLockState.idle) {
    _throttle = FrameThrottle(minInterval: _config.minFrameInterval, now: _now);
  }

  static Duration Function() _stopwatchClock() {
    final sw = Stopwatch()..start();
    return () => sw.elapsed;
  }

  final TrafficFrameAnalyzerFactory _loadAnalyzer;
  final TrafficLockConfig _config;
  final Duration Function() _now;
  final TrafficLockTracker _tracker;
  late final FrameThrottle _throttle;

  TrafficFrameAnalyzer? _analyzer;
  bool _analyzerLoaded = false;
  CameraService? _camera;
  LiveZoomHost? _zoom;
  int _generation = 0;
  bool _disposed = false;

  /// ตำแหน่งดวงไฟที่ทำให้นิ่งแล้ว (EMA) ของสี [_blobSignal]
  TrafficSignal? _blobSignal;
  double? _bx, _by, _br;
  int _blobMisses = 0;
  double _aspect = 3 / 4;

  /// ระดับซูมก่อนซูมเข้าอัตโนมัติ (null = ไม่ได้ซูมให้)
  double? _zoomBase;
  int _zoomEpoch = 0;

  /// จำนวนเฟรมที่วิเคราะห์จริง (สำหรับเทสต์)
  int processedFrames = 0;

  /// เวลาที่เธรดหลักใช้ส่งเฟรมล่าสุด (ไมโครวินาที ใช้วัดผล)
  int get lastSubmitMicros => _analyzer?.lastSubmitMicros ?? 0;

  bool get isStreaming =>
      value.status == LiveTrafficLockStatus.running ||
      value.status == LiveTrafficLockStatus.starting;

  void _set(LiveTrafficLockState s) {
    if (!_disposed && s != value) value = s;
  }

  @override
  Future<void> start(CameraService camera, {LiveZoomHost? zoom}) async {
    if (_disposed) return;
    if (identical(camera, _camera) && isStreaming) {
      _zoom = zoom;
      return;
    }
    if (_camera != null) await stop();
    final generation = ++_generation;
    _set(const LiveTrafficLockState(LiveTrafficLockStatus.starting));
    if (!_analyzerLoaded) {
      _analyzerLoaded = true;
      _analyzer = await _loadAnalyzer().catchError((Object _) => null);
      if (_disposed) {
        await _analyzer?.close();
        return;
      }
    }
    if (_disposed || generation != _generation) return;
    if (_analyzer == null || !camera.isReady || !camera.supportsLiveFrames) {
      _set(const LiveTrafficLockState(LiveTrafficLockStatus.unavailable));
      return;
    }
    _camera = camera;
    _zoom = zoom;
    _resetTracking();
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
        _zoom = null;
        _set(const LiveTrafficLockState(LiveTrafficLockStatus.unavailable));
      }
    }
  }

  /// หยุดรับเฟรม (ไม่ซูมคืน: หน้ากล้องหยุดก่อนถ่ายภาพ ภาพที่ถ่ายจึงเห็นเป้าที่ซูมไว้)
  @override
  Future<void> stop() async {
    _generation++;
    final camera = _camera;
    _camera = null;
    _zoom = null;
    _resetTracking();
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

  void _resetTracking() {
    _tracker.reset();
    _throttle.reset();
    _clearBlob();
    _zoomBase = null;
  }

  void _clearBlob() {
    _blobSignal = null;
    _bx = _by = _br = null;
    _blobMisses = 0;
  }

  /// ผู้ใช้ยังไม่ได้ซูมเองตั้งแต่เราซูมให้
  bool get _ownsZoom {
    final zoom = _zoom;
    return zoom != null &&
        _zoomBase != null &&
        zoom.manualZoomCount == _zoomEpoch;
  }

  /// กรอบเล็งของตัววิเคราะห์สี: ขยายตามซูมที่เราทำ เพื่อให้ครอบส่วนเดิมของฉาก
  double get _checkAim {
    const aim = TrafficSignalClassifier.aimFraction;
    final base = _zoomBase;
    final zoom = _zoom;
    if (!_ownsZoom || base == null || zoom == null || base <= 0) return aim;
    return (aim * zoom.zoom / base).clamp(aim, 0.6);
  }

  void _onFrame(int generation, LiveFrame frame) {
    if (_disposed || generation != _generation) return;
    final analyzer = _analyzer;
    if (analyzer == null || !_throttle.tryBegin()) return;
    final Future<TrafficFrameAnalysis?> pending;
    try {
      pending = analyzer.analyze(frame, aim: _checkAim);
    } on Object {
      _throttle.end();
      return;
    }
    pending.then(
      (analysis) {
        if (_disposed || generation != _generation) return;
        _throttle.end();
        if (analysis != null) _onAnalysis(analysis);
      },
      onError: (Object _) {
        if (!_disposed && generation == _generation) _throttle.end();
      },
    );
  }

  void _onAnalysis(TrafficFrameAnalysis a) {
    processedFrames++;
    if (a.uprightHeight > 0) _aspect = a.uprightWidth / a.uprightHeight;
    final model = a.model;
    final wasLocked = value.lock.isLocked;
    final update = _tracker.update(
      TrafficLockObservation.fromModel(model, a.colorCheck),
      _now(),
    );
    final locked = update.state.signal;
    // ติดตามดวงไฟของสีที่ล็อก (หรือสีที่โมเดลเห็นตอนกำลังจะล็อก)
    final follow =
        locked ?? TrafficLockObservation.fromModel(model, a.colorCheck).signal;
    _trackBlob(a.blob, follow);

    final target = locked == null ? null : _target();
    if (locked != null && !wasLocked) _zoomIn(target);
    if (locked == null && wasLocked) _zoomOut();

    final v = value;
    _set(
      LiveTrafficLockState(
        LiveTrafficLockStatus.running,
        lock: update.state,
        lockCount: v.lockCount + (update.newLock ? 1 : 0),
        announceCount: v.announceCount + (update.announce != null ? 1 : 0),
        announced: update.announce ?? v.announced,
        target: target,
        zoomedIn: locked != null && _ownsZoom,
      ),
    );
  }

  /// ทำให้ตำแหน่งดวงไฟนิ่ง: ขยับน้อยใช้ EMA, กระโดดไกลข้ามไปเลย,
  /// หาไม่เจอติดกัน 2 เฟรม = ไม่รู้ตำแหน่ง (กลับไปใช้กรอบเล็ง)
  void _trackBlob(LitBlob? blob, TrafficSignal? signal) {
    if (signal == null || signal != _blobSignal) _clearBlob();
    _blobSignal = signal;
    if (blob == null || signal == null || blob.signal != signal) {
      if (++_blobMisses >= 2) {
        _bx = _by = _br = null;
      }
      return;
    }
    _blobMisses = 0;
    final bx = _bx, by = _by, br = _br;
    if (bx == null ||
        by == null ||
        br == null ||
        (blob.cx - bx).abs() > 0.15 ||
        (blob.cy - by).abs() > 0.15) {
      _bx = blob.cx;
      _by = blob.cy;
      _br = blob.radius;
    } else {
      const a = 0.5;
      _bx = bx + a * (blob.cx - bx);
      _by = by + a * (blob.cy - by);
      _br = br + a * (blob.radius - br);
    }
  }

  LiveTrafficTarget _target() {
    final bx = _bx, by = _by, br = _br;
    if (bx == null || by == null || br == null) {
      return LiveTrafficTarget.reticle(aspect: _aspect);
    }
    return LiveTrafficTarget(cx: bx, cy: by, radius: br, aspect: _aspect);
  }

  void _zoomIn(LiveTrafficTarget? target) {
    final zoom = _zoom;
    if (zoom == null || zoom.maxZoom <= zoom.minZoom) return;
    final base = zoom.zoom;
    final level = (base * lockZoomFactor(target, maxFactor: _config.lockZoom))
        .clamp(zoom.minZoom, zoom.maxZoom);
    if (level - base < 0.05) return;
    _zoomBase = base;
    _zoomEpoch = zoom.manualZoomCount;
    zoom.animateZoomTo(level);
  }

  void _zoomOut() {
    final zoom = _zoom;
    final base = _zoomBase;
    if (zoom != null && base != null && _ownsZoom) zoom.animateZoomTo(base);
    _zoomBase = null;
  }

  @override
  void dispose() {
    _generation++;
    final camera = _camera;
    _camera = null;
    _zoom = null;
    _disposed = true;
    camera?.stopLiveFrames().catchError((Object _) {});
    _analyzer?.close();
    super.dispose();
  }
}
