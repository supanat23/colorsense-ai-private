import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// สี HSV: h เป็นองศา 0–360, s และ v อยู่ในช่วง 0–1
class Hsv {
  const Hsv(this.h, this.s, this.v);

  factory Hsv.fromRgb(num r, num g, num b) {
    final rf = r / 255, gf = g / 255, bf = b / 255;
    final maxV = math.max(rf, math.max(gf, bf));
    final minV = math.min(rf, math.min(gf, bf));
    final d = maxV - minV;
    double h;
    if (d == 0) {
      h = 0;
    } else if (maxV == rf) {
      h = 60 * (((gf - bf) / d) % 6);
    } else if (maxV == gf) {
      h = 60 * ((bf - rf) / d + 2);
    } else {
      h = 60 * ((rf - gf) / d + 4);
    }
    if (h < 0) h += 360;
    return Hsv(h, maxV == 0 ? 0 : d / maxV, maxV);
  }

  final double h;
  final double s;
  final double v;
}

/// พื้นที่สี่เหลี่ยมจัตุรัสของกรอบเล็งในภาพ (หน่วยพิกเซล)
class AimRegion {
  const AimRegion(this.left, this.top, this.size);

  /// กรอบเล็งกลางที่ ([cx], [cy]) เป็นสัดส่วน 0..1 ขนาด [aim] เท่าของด้านสั้นของภาพ
  factory AimRegion.of(img.Image image, double cx, double cy, double aim) {
    final shortSide = math.min(image.width, image.height);
    final size = math.max(4, (shortSide * aim).round()).clamp(1, shortSide);
    final left = (cx * image.width - size / 2).round().clamp(
      0,
      image.width - size,
    );
    final top = (cy * image.height - size / 2).round().clamp(
      0,
      image.height - size,
    );
    return AimRegion(left, top, size);
  }

  final int left;
  final int top;
  final int size;

  /// อ่านพิกเซลในกรอบแบบเว้นช่วง (ไม่เกินประมาณ [maxSide] x [maxSide] จุด)
  /// อ่านอย่างเดียว ไม่แก้ไขภาพ
  Iterable<Hsv> sample(img.Image image, {int maxSide = 64}) sync* {
    final step = math.max(1, (size / maxSide).ceil());
    for (var y = top; y < top + size; y += step) {
      for (var x = left; x < left + size; x += step) {
        final p = image.getPixel(x, y);
        yield Hsv.fromRgb(p.r, p.g, p.b);
      }
    }
  }
}
