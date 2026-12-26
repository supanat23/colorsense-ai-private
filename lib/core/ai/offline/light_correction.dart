import 'dart:math' as math;

import 'pixel_sampler.dart';

/// ความสว่างฐาน (ลักซ์) ที่ใช้ปรับค่าสีก่อนหาชื่อสี **แก้ที่นี่ที่เดียว**
///
/// ไม่ใช่ค่าที่วัดได้: แอปไม่รู้ลักซ์จริง ใช้ความสว่างโดยทั่วไปของแสงแต่ละชนิด
/// ([LightType.typicalLux]) เทียบกับค่าฐานนี้เพื่อประมาณว่าควรชดเชยความมืดเท่าไร
const double baseLux = 1000;

/// กล้องปรับความสว่างเองไปเกือบหมดแล้ว เหลือส่วนที่ต้องชดเชยเพียงเล็กน้อย
/// (0 = กล้องปรับครบ, 1 = กล้องไม่ปรับเลย)
const double _exposureResidual = 0.1;

/// กล้องแก้สีของแสงเองไปส่วนใหญ่แล้ว ค่านี้คือส่วนที่มักเหลืออยู่ในภาพ
/// ชดเชยเต็ม 1.0 จะแก้เกินจนของสีขาวกลายเป็นฟ้า
const double _castResidual = 0.35;

/// ตัวชดเชยแสงตอนหาชื่อสี ไม่แก้พิกเซลของภาพและไม่เปลี่ยนค่าที่วัดได้
abstract interface class LightCorrection {
  /// สีที่น่าจะเห็นในแสงขาวที่ความสว่างฐาน
  RgbSample apply(RgbSample c);
}

/// ชนิดแสงที่ผู้ใช้เลือก
enum LightType implements LightCorrection {
  /// ไม่ชดเชย ใช้สีตามที่กล้องเห็น (ค่าเริ่มต้น)
  normal(0.3127, 0.3290, baseLux),
  sun(0.3403, 0.3500, 50000),
  shade(0.2952, 0.3048, 5000),
  warmBulb(0.4513, 0.4077, 150),
  whiteBulb(0.3805, 0.3768, 300);

  const LightType(this._x, this._y, this.typicalLux);

  /// พิกัดสีของแสง (CIE 1931 xy)
  final double _x, _y;

  /// ความสว่างโดยทั่วไปของแสงชนิดนี้ (ค่าประมาณ ไม่ใช่ค่าที่วัด)
  final double typicalLux;

  /// ตัวชดเชยที่ส่งให้ตัวจำแนกสี (null = ไม่ต้องชดเชย)
  LightCorrection? get correction => this == normal ? null : this;

  /// กำลังขยาย R G B ใน linear sRGB
  (double, double, double) get gains {
    if (this == normal) return (1, 1, 1);
    final x = _x / _y, z = (1 - _x - _y) / _y;
    double channel(double v) =>
        1 / math.pow(math.max(v, 0.02), _castResidual).toDouble();
    // แสงน้อยกว่าฐาน = สว่างขึ้น แสงมากกว่าฐานกล้องลดเองได้ครบ จึงไม่ทำให้มืดลง
    final exposure = math
        .pow(math.max(1.0, baseLux / typicalLux), _exposureResidual)
        .toDouble();
    return (
      channel(3.2404542 * x - 1.5371385 - 0.4985314 * z) * exposure,
      channel(-0.9692660 * x + 1.8760108 + 0.0415560 * z) * exposure,
      channel(0.0556434 * x - 0.2040259 + 1.0572252 * z) * exposure,
    );
  }

  @override
  RgbSample apply(RgbSample c) {
    // ขาวโพลน: ข้อมูลสีของแสงหายไปแล้ว ถ้าชดเชยจะกลายเป็นฟ้า
    if (this == normal || math.min(c.r, math.min(c.g, c.b)) >= 245) return c;
    final (r, g, b) = gains;
    return scaleLinear(c, r, g, b);
  }
}

double srgbToLinear(int v) {
  final c = v / 255;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

int linearToSrgb(double v) {
  final c = v.clamp(0.0, 1.0);
  final s = c <= 0.0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return (s * 255).round().clamp(0, 255);
}

/// คูณแต่ละช่องสีใน linear sRGB
RgbSample scaleLinear(RgbSample c, double r, double g, double b) => RgbSample(
  linearToSrgb(srgbToLinear(c.r) * r),
  linearToSrgb(srgbToLinear(c.g) * g),
  linearToSrgb(srgbToLinear(c.b) * b),
  pixelCount: c.pixelCount,
);
