import 'dart:math' as math;

import 'color_classifier.dart';
import 'pixel_sampler.dart';

/// ค่าเริ่มต้นของการทำให้สีสดนิ่ง
///
/// - [liveEmaAlpha] น้ำหนักของค่าใหม่ใน EMA (ยิ่งน้อยยิ่งนิ่งแต่ช้า) ใช้กับการแกว่งเล็กน้อย
/// - [liveStableSamples] ผลจำแนกใหม่ต้องเหมือนกันติดกันกี่ครั้งจึงเปลี่ยนชื่อสีที่แสดง
/// - [liveSnapDistance] ค่าสีกระโดดไกลกว่านี้ (ระยะ RGB) = ผู้ใช้เล็งสีใหม่
///   ถ้าเฟรมถัดไปยืนยัน ข้าม EMA ไปที่สีใหม่ทันที ถ้าไม่ยืนยัน = เฟรมผิดปกติ ทิ้งไป
const double liveEmaAlpha = 0.35;
const int liveStableSamples = 2;
const double liveSnapDistance = 40;

/// ระยะห่างขั้นต่ำระหว่างเฟรมที่นำมาวิเคราะห์ (~10 เฟรมต่อวินาที)
///
/// การวัดสีสดอ่านเฉพาะพื้นที่เล็ก ๆ รอบจุดเล็ง (ราว 0.1 ms ต่อเฟรม)
/// จึงวิเคราะห์ถี่ขึ้นได้โดยไม่กระทบเธรดหลัก
const Duration liveMinFrameInterval = Duration(milliseconds: 100);

/// ทำให้ผลสีสดไม่กะพริบแต่ยังตอบสนองเร็ว
///
/// - การแกว่งเล็กน้อย (ไม่เกิน [snapDistance]): เฉลี่ย RGB แบบ EMA แล้วเปลี่ยนชื่อสี
///   ก็ต่อเมื่อผลจำแนกใหม่เหมือนกันติดกันอย่างน้อย [requiredStreak] ครั้ง (hysteresis)
/// - ค่ากระโดดไกล: เฟรมเดียวถือเป็นเฟรมผิดปกติ (เช่น มือบัง แสงสะท้อน) ไม่นำมาเฉลี่ย
///   ถ้าเฟรมถัดไปกระโดดไปที่เดียวกัน = ผู้ใช้เล็งสีใหม่จริง ข้ามไปที่สีใหม่ทันที
///   (สองเฟรมที่ยืนยันกันแทน hysteresis ไม่ต้องรอ EMA ค่อย ๆ ไหล)
///
/// ใช้ตัวจำแนกเดียวกับหน้าผล ชื่อสีและ ColorSym จึงตรงกับหน้าผลเสมอ
class LiveColorStabilizer {
  LiveColorStabilizer(
    this.classify, {
    this.alpha = liveEmaAlpha,
    this.requiredStreak = liveStableSamples,
    this.snapDistance = liveSnapDistance,
  }) : assert(alpha > 0 && alpha <= 1),
       assert(requiredStreak >= 1),
       assert(snapDistance > 0);

  final ColorMatch Function(RgbSample sample) classify;
  final double alpha;
  final int requiredStreak;
  final double snapDistance;

  double? _r, _g, _b;

  /// ค่าที่กระโดดไกลในเฟรมก่อน (รอเฟรมถัดไปยืนยัน)
  RgbSample? _jump;
  ColorMatch? _stable;
  String? _candidate;
  int _streak = 0;

  /// ผลที่นิ่งแล้ว (null = ยังไม่มีผล)
  ColorMatch? get stable => _stable;

  /// ค่าสีหลังเฉลี่ย EMA ล่าสุด
  RgbSample? get smoothed =>
      _r == null ? null : RgbSample(_r!.round(), _g!.round(), _b!.round());

  static String _keyOf(ColorMatch m) =>
      '${m.reference.id}|${m.isApproximate ? 'approx' : 'sure'}';

  /// ใส่ค่าที่วัดได้หนึ่งครั้ง คืน true เมื่อชื่อสีที่ควรแสดงเปลี่ยน
  bool add(RgbSample sample) {
    if (_r == null) {
      _r = sample.r.toDouble();
      _g = sample.g.toDouble();
      _b = sample.b.toDouble();
    } else if (_distance(sample, _r!, _g!, _b!) > snapDistance) {
      final jump = _jump;
      if (jump == null ||
          _distance(
                sample,
                jump.r.toDouble(),
                jump.g.toDouble(),
                jump.b.toDouble(),
              ) >
              snapDistance) {
        // เฟรมเดียวยังไม่เชื่อ: จำไว้ รอเฟรมถัดไป ไม่แตะค่าเฉลี่ย
        _jump = sample;
        return false;
      }
      // สองเฟรมติดกันยืนยันสีใหม่: ข้ามไปที่สีใหม่ทันที
      _jump = null;
      _r = (jump.r + sample.r) / 2;
      _g = (jump.g + sample.g) / 2;
      _b = (jump.b + sample.b) / 2;
      final match = classify(smoothed!);
      final changed = _stable == null || _keyOf(match) != _keyOf(_stable!);
      _stable = match;
      _resetCandidate();
      return changed;
    } else {
      _r = _r! + alpha * (sample.r - _r!);
      _g = _g! + alpha * (sample.g - _g!);
      _b = _b! + alpha * (sample.b - _b!);
    }
    _jump = null;
    final match = classify(smoothed!);
    final stable = _stable;
    if (stable == null) {
      // ผลแรก: แสดงทันทีเพื่อให้ผู้ใช้ไม่ต้องรอ
      _stable = match;
      _resetCandidate();
      return true;
    }
    final key = _keyOf(match);
    if (key == _keyOf(stable)) {
      _stable = match; // ชื่อเดิม ปรับค่าสีตามล่าสุดแบบเงียบ ๆ
      _resetCandidate();
      return false;
    }
    if (key == _candidate) {
      _streak++;
    } else {
      _candidate = key;
      _streak = 1;
    }
    if (_streak >= requiredStreak) {
      _stable = match;
      _resetCandidate();
      return true;
    }
    return false;
  }

  static double _distance(RgbSample s, double r, double g, double b) {
    final dr = s.r - r, dg = s.g - g, db = s.b - b;
    return math.sqrt(dr * dr + dg * dg + db * db);
  }

  void _resetCandidate() {
    _candidate = null;
    _streak = 0;
  }

  /// ล้างค่าทั้งหมด (เช่น ปิดโหมดสีสด หรือเปิดกล้องใหม่)
  void reset() {
    _r = _g = _b = null;
    _jump = null;
    _stable = null;
    _resetCandidate();
  }
}

/// จำกัดอัตราการประมวลผลเฟรม: ไม่เร็วกว่า [minInterval]
/// และทิ้งเฟรมที่มาระหว่างที่เฟรมก่อนยังประมวลผลไม่เสร็จ
class FrameThrottle {
  FrameThrottle({
    this.minInterval = liveMinFrameInterval,
    Duration Function()? now,
  }) : _now = now ?? _stopwatchClock();

  final Duration minInterval;
  final Duration Function() _now;
  bool _busy = false;
  Duration? _last;

  static Duration Function() _stopwatchClock() {
    final sw = Stopwatch()..start();
    return () => sw.elapsed;
  }

  bool get busy => _busy;

  /// คืน true ถ้าเฟรมนี้ควรถูกประมวลผล (แล้วต้องเรียก [end] เมื่อเสร็จ)
  bool tryBegin() {
    if (_busy) return false;
    final now = _now();
    final last = _last;
    if (last != null && now - last < minInterval) return false;
    _busy = true;
    _last = now;
    return true;
  }

  void end() => _busy = false;

  void reset() {
    _busy = false;
    _last = null;
  }
}
