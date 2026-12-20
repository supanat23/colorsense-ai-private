import 'color_classifier.dart';
import 'pixel_sampler.dart';

/// ค่าเริ่มต้นของการทำให้สีสดนิ่ง
///
/// - [liveEmaAlpha] น้ำหนักของค่าใหม่ใน EMA (ยิ่งน้อยยิ่งนิ่งแต่ช้า)
/// - [liveStableSamples] ผลจำแนกใหม่ต้องเหมือนกันติดกันกี่ครั้งจึงเปลี่ยนชื่อสีที่แสดง
const double liveEmaAlpha = 0.35;
const int liveStableSamples = 3;

/// ระยะห่างขั้นต่ำระหว่างเฟรมที่นำมาวิเคราะห์ (~4.5 เฟรมต่อวินาที)
const Duration liveMinFrameInterval = Duration(milliseconds: 220);

/// ทำให้ผลสีสดไม่กะพริบ: เฉลี่ย RGB แบบ EMA แล้วเปลี่ยนชื่อสีที่แสดง
/// ก็ต่อเมื่อผลจำแนกใหม่เหมือนกันติดกันอย่างน้อย [requiredStreak] ครั้ง (hysteresis)
///
/// ใช้ตัวจำแนกเดียวกับหน้าผล ชื่อสีและ ColorSym จึงตรงกับหน้าผลเสมอ
class LiveColorStabilizer {
  LiveColorStabilizer(
    this.classify, {
    this.alpha = liveEmaAlpha,
    this.requiredStreak = liveStableSamples,
  }) : assert(alpha > 0 && alpha <= 1),
       assert(requiredStreak >= 1);

  final ColorMatch Function(RgbSample sample) classify;
  final double alpha;
  final int requiredStreak;

  double? _r, _g, _b;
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
    } else {
      _r = _r! + alpha * (sample.r - _r!);
      _g = _g! + alpha * (sample.g - _g!);
      _b = _b! + alpha * (sample.b - _b!);
    }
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

  void _resetCandidate() {
    _candidate = null;
    _streak = 0;
  }

  /// ล้างค่าทั้งหมด (เช่น ปิดโหมดสีสด หรือเปิดกล้องใหม่)
  void reset() {
    _r = _g = _b = null;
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
