import 'package:material_ui/material_ui.dart' show immutable;

import 'traffic_light_model.dart';
import 'traffic_signal_classifier.dart';

/// ค่าปรับแต่งของการล็อกไฟจราจรแบบสด (ฟีเจอร์ทดลอง)
@immutable
class TrafficLockConfig {
  const TrafficLockConfig({
    this.lockFrames = 3,
    this.lockThreshold = defaultLockThreshold,
    this.releaseFrames = 4,
    this.minFrameInterval = const Duration(milliseconds: 150),
    this.lockZoom = 2.0,
    this.minAnnounceGap = const Duration(seconds: 2),
    this.repeatAfter = const Duration(seconds: 8),
  }) : assert(lockFrames >= 1),
       assert(releaseFrames >= 1);

  /// เข้มกว่าเกณฑ์ของหน้าถ่ายภาพ ([TrafficLightModelRunner.minConfidence] 0.8)
  /// เพราะภาพสดเบลอ/สั่นได้ และผู้ใช้ไม่ได้เลือกจุดเอง
  static const double defaultLockThreshold =
      TrafficLightModelRunner.minConfidence + 0.05;

  /// คลาสเดียวกันต้องชนะติดกันกี่เฟรมจึงล็อก (หรือเปลี่ยนเป้า)
  final int lockFrames;

  /// ความมั่นใจขั้นต่ำของโมเดลที่นับว่าเห็นไฟ
  final double lockThreshold;

  /// เฟรมที่ไม่ใช่เป้าเดิม (ไม่พบไฟ / ไม่มั่นใจ / สลับไปมา) ติดกันกี่เฟรมจึงปลดล็อก
  final int releaseFrames;

  /// ระยะห่างขั้นต่ำระหว่างเฟรมที่นำมารันโมเดล (150 ms ≈ 6.7 ครั้ง/วินาที)
  /// โมเดลรันบน worker isolate และเฟรมที่มาระหว่างประมวลผลถูกทิ้ง
  /// เครื่องช้าจึงได้อัตราเท่าที่ทำไหวเอง (ล็อกได้ใน ~0.45 วินาทีบนเครื่องที่ทันอัตรานี้)
  final Duration minFrameInterval;

  /// ล็อกแล้วซูมเข้าเท่าไรของระดับซูมเดิม (1 = ไม่ซูม)
  final double lockZoom;

  /// เป้าเปลี่ยนสี: เว้นจากประกาศครั้งก่อนอย่างน้อยเท่านี้ (รอแล้วค่อยพูด ไม่ทิ้ง)
  final Duration minAnnounceGap;

  /// เป้าสีเดิมหลุดแล้วกลับมาล็อกใหม่: พูดซ้ำได้เมื่อห่างจากครั้งก่อนเท่านี้
  final Duration repeatAfter;
}

/// ผลของหนึ่งเฟรม: คำตอบของโมเดล + ผลวิเคราะห์สีในกรอบเล็งของเฟรมเดียวกัน
@immutable
class TrafficLockObservation {
  const TrafficLockObservation({
    required this.signal,
    required this.confidence,
    required this.colorCheck,
  });

  /// แปลงผลโมเดล (ไม่สนเกณฑ์ของหน้าถ่ายภาพ ใช้เกณฑ์ของตัวล็อกแทน)
  factory TrafficLockObservation.fromModel(
    TrafficLightModelResult model,
    TrafficSignal colorCheck,
  ) => TrafficLockObservation(
    signal: switch (model.top) {
      TrafficLightClass.red => TrafficSignal.red,
      TrafficLightClass.yellow => TrafficSignal.yellow,
      TrafficLightClass.green => TrafficSignal.green,
      TrafficLightClass.noLight => null,
    },
    confidence: model.confidence,
    colorCheck: colorCheck,
  );

  /// สีไฟที่โมเดลให้คะแนนสูงสุด (null = ไม่พบไฟจราจร)
  final TrafficSignal? signal;
  final double confidence;

  /// ผลของตัววิเคราะห์สีเดิม ([TrafficSignalClassifier]) บนเฟรมเดียวกัน
  final TrafficSignal colorCheck;
}

/// สถานะการล็อกที่ UI ต้องแสดง
@immutable
class TrafficLockState {
  const TrafficLockState({this.signal, this.confirmed = false});

  static const searching = TrafficLockState();

  /// ไฟที่ล็อกอยู่ (null = กำลังค้นหา)
  final TrafficSignal? signal;

  /// ตัววิเคราะห์สีเห็นตรงกับโมเดลในเฟรมล่าสุด (false = ไม่แน่ใจ ห้ามพูด)
  final bool confirmed;

  bool get isLocked => signal != null;

  @override
  bool operator ==(Object other) =>
      other is TrafficLockState &&
      other.signal == signal &&
      other.confirmed == confirmed;

  @override
  int get hashCode => Object.hash(signal, confirmed);

  @override
  String toString() => 'TrafficLockState($signal, confirmed: $confirmed)';
}

@immutable
class TrafficLockUpdate {
  const TrafficLockUpdate(this.state, {this.newLock = false, this.announce});

  final TrafficLockState state;

  /// เพิ่งล็อกเป้าใหม่ หรือเปลี่ยนเป็นสีใหม่ในเฟรมนี้ (ใช้สั่นเบา ๆ)
  final bool newLock;

  /// สีที่ควรประกาศด้วยเสียงในเฟรมนี้ (null = ไม่พูด)
  final TrafficSignal? announce;
}

/// เครื่องสถานะของการล็อกไฟจราจรแบบสด (ไม่มี UI ทดสอบได้ด้วยข้อมูลล้วน)
///
/// - ล็อกเมื่อคลาสเดียวกัน (ไม่ใช่ "ไม่พบไฟ") ชนะติดกัน [TrafficLockConfig.lockFrames]
///   เฟรม ด้วยความมั่นใจ ≥ [TrafficLockConfig.lockThreshold]
/// - ปลดล็อกเมื่อมีเฟรมที่ไม่ยืนยันเป้าเดิมติดกัน [TrafficLockConfig.releaseFrames]
///   เฟรม (ไม่พบไฟ ไม่มั่นใจ หรือผลสลับไปมา) = hysteresis
/// - เปลี่ยนเป้าเป็นสีอื่นได้เมื่อสีใหม่นิ่งครบจำนวนเฟรมเช่นกัน
/// - ตัววิเคราะห์สีไม่ตรงกับโมเดล = ไม่แน่ใจ ([TrafficLockState.confirmed] false) และไม่พูด
/// - ประกาศเฉพาะเมื่อเป้าเปลี่ยน และเว้นช่วง (cooldown) ไม่ให้พูดถี่
class TrafficLockTracker {
  TrafficLockTracker([this.config = const TrafficLockConfig()]);

  final TrafficLockConfig config;

  TrafficSignal? _locked;
  bool _confirmed = false;
  TrafficSignal? _candidate;
  int _streak = 0;
  int _misses = 0;

  TrafficSignal? _announced;
  Duration? _announcedAt;
  bool _releasedSinceAnnounce = false;

  TrafficLockState get state => TrafficLockState(
    signal: _locked,
    confirmed: _locked != null && _confirmed,
  );

  TrafficLockUpdate update(TrafficLockObservation o, Duration now) {
    final seen = o.signal;
    final strong = seen != null && o.confidence >= config.lockThreshold;
    final agrees = strong && o.colorCheck == seen;
    var newLock = false;

    if (strong && seen == _locked) {
      // ยืนยันเป้าเดิม
      _misses = 0;
      _candidate = null;
      _streak = 0;
      _confirmed = agrees;
    } else {
      if (strong) {
        if (seen == _candidate) {
          _streak++;
        } else {
          _candidate = seen;
          _streak = 1;
        }
      } else {
        _candidate = null;
        _streak = 0;
      }
      if (_locked != null) _misses++;

      if (_candidate != null && _streak >= config.lockFrames) {
        _locked = _candidate;
        _confirmed = agrees;
        _candidate = null;
        _streak = 0;
        _misses = 0;
        newLock = true;
      } else if (_locked != null && _misses >= config.releaseFrames) {
        _locked = null;
        _confirmed = false;
        _misses = 0;
        _releasedSinceAnnounce = true;
      }
    }

    return TrafficLockUpdate(
      state,
      newLock: newLock,
      announce: _maybeAnnounce(now),
    );
  }

  TrafficSignal? _maybeAnnounce(Duration now) {
    final locked = _locked;
    if (locked == null || !_confirmed) return null;
    final last = _announcedAt;
    final since = last == null ? null : now - last;
    final bool should;
    if (since == null) {
      should = true;
    } else if (locked != _announced) {
      should = since >= config.minAnnounceGap;
    } else {
      should = _releasedSinceAnnounce && since >= config.repeatAfter;
    }
    if (!should) return null;
    _announced = locked;
    _announcedAt = now;
    _releasedSinceAnnounce = false;
    return locked;
  }

  /// ล้างทุกอย่าง (หยุดสตรีม หรือปิดฟีเจอร์)
  void reset() {
    _locked = null;
    _confirmed = false;
    _candidate = null;
    _streak = 0;
    _misses = 0;
    _announced = null;
    _announcedAt = null;
    _releasedSinceAnnounce = false;
  }
}
