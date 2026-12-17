import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart' show immutable;

/// ค่าเฉลี่ยสีที่วัดได้จากภาพ (ค่าจริง ไม่ผ่านธีมหรือการปรับแต่งใด ๆ)
@immutable
class RgbSample {
  const RgbSample(this.r, this.g, this.b, {this.pixelCount = 1});

  final int r;
  final int g;
  final int b;

  /// จำนวนพิกเซลที่ใช้เฉลี่ย (หลังตัดค่าสุดขั้วแล้ว)
  final int pixelCount;

  String get hex =>
      '#${[r, g, b].map((v) => v.toRadixString(16).padLeft(2, '0')).join()}'
          .toUpperCase();

  @override
  bool operator ==(Object other) =>
      other is RgbSample && other.r == r && other.g == g && other.b == b;

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() => 'RgbSample($r, $g, $b)';
}

/// ถอดรหัสภาพและหมุนตาม EXIF orientation ให้พิกัดตรงกับภาพที่ผู้ใช้เห็น
///
/// ไม่แก้ค่าสีของพิกเซล (การหมุน/กลับด้านย้ายตำแหน่งพิกเซลเท่านั้น)
/// ควรเรียกผ่าน `compute()` เพราะภาพจากกล้องมีขนาดใหญ่
img.Image? decodeOriented(Uint8List bytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } on Object {
    return null; // ไฟล์เสียหรือไม่ใช่ภาพ
  }
  if (decoded == null) return null;
  return applyExifOrientation(decoded);
}

/// หมุน/กลับภาพตาม EXIF orientation แล้วล้างค่า orientation (คืนภาพใหม่)
img.Image applyExifOrientation(img.Image image) {
  if (!image.exif.imageIfd.hasOrientation || image.exif.imageIfd.orientation == 1) {
    return image;
  }
  return img.bakeOrientation(image);
}

int _channel(num v, num maxValue) =>
    maxValue == 255 ? v.toInt() : (v / maxValue * 255).round().clamp(0, 255);

/// ค่าเฉลี่ย RGB ของพิกเซลในวงกลมรัศมี [radius] รอบจุด ([x], [y])
///
/// - ไม่แก้ไขภาพต้นฉบับ อ่านค่าอย่างเดียว
/// - ตัดพิกเซลที่สว่างที่สุดและมืดที่สุดออกฝั่งละ [trimFraction] (ค่าเริ่มต้น 10%)
///   ก่อนเฉลี่ย เพื่อลดผลจากแสงสะท้อนและเงา
/// - จุดที่อยู่ริมภาพใช้เฉพาะพิกเซลที่อยู่ในภาพ
RgbSample samplePatch(
  img.Image image,
  int x,
  int y, {
  int radius = 7,
  double trimFraction = 0.1,
}) {
  if (image.width == 0 || image.height == 0) {
    throw ArgumentError('ภาพว่าง');
  }
  final cx = x.clamp(0, image.width - 1);
  final cy = y.clamp(0, image.height - 1);
  final r2 = radius * radius;
  final maxValue = image.maxChannelValue;

  final pixels = <(int, int, int, double)>[];
  for (var dy = -radius; dy <= radius; dy++) {
    final py = cy + dy;
    if (py < 0 || py >= image.height) continue;
    for (var dx = -radius; dx <= radius; dx++) {
      final px = cx + dx;
      if (px < 0 || px >= image.width || dx * dx + dy * dy > r2) continue;
      final p = image.getPixel(px, py);
      final r = _channel(p.r, maxValue);
      final g = _channel(p.g, maxValue);
      final b = _channel(p.b, maxValue);
      pixels.add((r, g, b, 0.2126 * r + 0.7152 * g + 0.0722 * b));
    }
  }

  pixels.sort((a, b) => a.$4.compareTo(b.$4));
  final trim = (pixels.length * trimFraction).floor();
  final kept = pixels.sublist(trim, pixels.length - trim);

  var sr = 0, sg = 0, sb = 0;
  for (final (r, g, b, _) in kept) {
    sr += r;
    sg += g;
    sb += b;
  }
  final n = kept.length;
  return RgbSample(
    (sr / n).round(),
    (sg / n).round(),
    (sb / n).round(),
    pixelCount: n,
  );
}

/// เหมือน [samplePatch] แต่รับพิกัดแบบสัดส่วน 0..1 (เช่น 0.5, 0.5 = กลางภาพ)
RgbSample samplePatchAt(
  img.Image image,
  double fx,
  double fy, {
  int radius = 7,
  double trimFraction = 0.1,
}) {
  final x = (fx.clamp(0.0, 1.0) * (image.width - 1)).round();
  final y = (fy.clamp(0.0, 1.0) * (image.height - 1)).round();
  return samplePatch(image, x, y, radius: radius, trimFraction: trimFraction);
}
