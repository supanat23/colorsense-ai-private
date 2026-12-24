import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show immutable;

import 'pixel_sampler.dart';

/// ค่าความสว่าง (linear) ของกระดาษขาวทั่วไปในแสงปกติ
const double _paperWhite = 0.80;

/// กำลังขยายสูงสุด กันภาพมืดจัดถูกขยายจนเหลือแต่ noise
const double _maxGain = 8;

double _toLinear(int v) {
  final c = v / 255;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

int _fromLinear(double v) {
  final c = v.clamp(0.0, 1.0);
  final s = c <= 0.0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return (s * 255).round().clamp(0, 255);
}

/// ของสีขาวในภาพที่ผู้ใช้ชี้ให้ดู ใช้ชดเชยสีและความสว่างของแสงตอนเรียกชื่อสี
///
/// ไม่แก้พิกเซลของภาพ และไม่เปลี่ยน HEX/RGB/Lab ที่รายงาน
/// ค่าที่ชดเชยแล้วใช้หาชื่อสีเท่านั้น
@immutable
class WhiteReference {
  const WhiteReference._(this.sample, this._r, this._g, this._b);

  /// สีของจุดขาวที่วัดได้จริง
  final RgbSample sample;
  final double _r, _g, _b;

  /// คืน null ถ้าจุดนั้นไม่น่าเป็นของสีขาว (มืดเกินไป หรือสีจัดเกินกว่าแสงจะทำได้)
  static WhiteReference? tryFrom(RgbSample sample) {
    final r = _toLinear(sample.r);
    final g = _toLinear(sample.g);
    final b = _toLinear(sample.b);
    final high = math.max(r, math.max(g, b));
    final low = math.min(r, math.min(g, b));
    // แสงหลอดไส้ทำให้กระดาษขาวออกส้มได้มาก แต่ช่องสีเขียวไม่เคยต่ำสุดหรือหายไปเกือบหมด
    if (high < 0.12 || low < high * 0.12 || g < high * 0.4) return null;
    double gain(double v) => math.min(_paperWhite / v, _maxGain);
    return WhiteReference._(sample, gain(r), gain(g), gain(b));
  }

  /// สีที่น่าจะเห็นในแสงขาวปกติ
  RgbSample apply(RgbSample c) => RgbSample(
    _fromLinear(_toLinear(c.r) * _r),
    _fromLinear(_toLinear(c.g) * _g),
    _fromLinear(_toLinear(c.b) * _b),
    pixelCount: c.pixelCount,
  );
}
