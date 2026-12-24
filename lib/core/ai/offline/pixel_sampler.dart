import 'dart:math' as math;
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
  return _grayToRgb(applyExifOrientation(decoded));
}

/// ภาพขาวดำที่เก็บช่องเดียว (หรือช่องเทา + alpha) อ่าน g/b ได้ผิด
/// จึงกระจายค่าเทาเดิมไปครบ R, G, B (ค่าไม่เปลี่ยน ไฟล์ต้นฉบับไม่ถูกแตะ)
img.Image _grayToRgb(img.Image image) {
  if (image.numChannels > 2) return image;
  final out = img.Image(
    width: image.width,
    height: image.height,
    format: image.palette?.format ?? image.format,
  );
  for (final p in image) {
    out.setPixelRgb(p.x, p.y, p.r, p.r, p.r);
  }
  return out;
}

/// หมุน/กลับภาพตาม EXIF orientation แล้วล้างค่า orientation (คืนภาพใหม่)
img.Image applyExifOrientation(img.Image image) {
  if (!image.exif.imageIfd.hasOrientation ||
      image.exif.imageIfd.orientation == 1) {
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

/// จำนวนช่องต่อสีในฮิสโทแกรม (3 บิต = 8 ช่อง → 512 ช่องรวม)
const int _binBits = 3;
const int _bins = 1 << _binBits;
const int _shift = 8 - _binBits;

/// น้ำหนักของพิกเซลที่ห่างจุดเล็ง [distance] ในพื้นที่วัดรัศมี [radius]
/// กลางพื้นที่ได้ 16 ขอบได้ 4 (จุดที่ผู้ใช้เล็งสำคัญกว่าขอบ)
int centerWeight(int distance, int radius) =>
    radius <= 0 ? 16 : 16 - (12 * math.min(distance, radius)) ~/ radius;

/// หาสีเด่นของพื้นที่วัดเล็ก ๆ (ใช้ทั้งภาพสดและภาพถ่าย)
///
/// สีเด่น = ช่องฮิสโทแกรม RGB แบบหยาบที่น้ำหนักรวมมากที่สุด (รวมช่องติดกัน)
/// แล้วเฉลี่ยเฉพาะพิกเซลในกลุ่มนั้น พื้นหลัง ลาย หรือจุดสะท้อนแสงจึงไม่ปนเข้ามา
/// ใช้บัฟเฟอร์เดิมซ้ำ ไม่จองหน่วยความจำใหม่ทุกครั้ง
class DominantPatchFinder {
  Uint16List _binOf = Uint16List(0);
  final Int32List _hist = Int32List(_bins * _bins * _bins);

  /// [rgb] เรียง R, G, B ต่อพิกเซล จำนวน [n] พิกเซล (n > 0)
  RgbSample find(Uint8List rgb, Int32List weights, int n) {
    if (_binOf.length < n) _binOf = Uint16List(n);
    final binOf = _binOf, hist = _hist;
    hist.fillRange(0, hist.length, 0);
    for (var k = 0, o = 0; k < n; k++, o += 3) {
      final bin =
          ((rgb[o] >> _shift) << (2 * _binBits)) |
          ((rgb[o + 1] >> _shift) << _binBits) |
          (rgb[o + 2] >> _shift);
      binOf[k] = bin;
      hist[bin] += weights[k];
    }
    // รวมช่องติดกัน 3x3x3: สีที่แบ่งคร่อมขอบช่องไม่ถูกแยกกลุ่ม
    var best = 0, bestWeight = -1;
    for (var bin = 0; bin < hist.length; bin++) {
      if (hist[bin] == 0) continue;
      final w = _neighbourhood(bin);
      if (w > bestWeight || (w == bestWeight && hist[bin] > hist[best])) {
        best = bin;
        bestWeight = w;
      }
    }
    final br = best >> (2 * _binBits);
    final bg = (best >> _binBits) & (_bins - 1);
    final bb = best & (_bins - 1);
    var sr = 0, sg = 0, sb = 0, kept = 0;
    for (var k = 0, o = 0; k < n; k++, o += 3) {
      final bin = binOf[k];
      if (((bin >> (2 * _binBits)) - br).abs() > 1 ||
          (((bin >> _binBits) & (_bins - 1)) - bg).abs() > 1 ||
          ((bin & (_bins - 1)) - bb).abs() > 1) {
        continue;
      }
      sr += rgb[o];
      sg += rgb[o + 1];
      sb += rgb[o + 2];
      kept++;
    }
    return RgbSample(
      (sr / kept).round(),
      (sg / kept).round(),
      (sb / kept).round(),
      pixelCount: kept,
    );
  }

  int _neighbourhood(int bin) {
    final r = bin >> (2 * _binBits);
    final g = (bin >> _binBits) & (_bins - 1);
    final b = bin & (_bins - 1);
    var sum = 0;
    for (var dr = -1; dr <= 1; dr++) {
      final rr = r + dr;
      if (rr < 0 || rr >= _bins) continue;
      for (var dg = -1; dg <= 1; dg++) {
        final gg = g + dg;
        if (gg < 0 || gg >= _bins) continue;
        final base = (rr << (2 * _binBits)) | (gg << _binBits);
        for (var db = -1; db <= 1; db++) {
          final bb = b + db;
          if (bb < 0 || bb >= _bins) continue;
          sum += _hist[base | bb];
        }
      }
    }
    return sum;
  }
}

/// รัศมีพื้นที่วัดของภาพถ่าย: 0.6% ของด้านสั้น อย่างน้อย 7 พิกเซล
///
/// ภาพ 12 ล้านพิกเซลจึงวัดพื้นที่จริงบนวัตถุใกล้เคียงกับภาพเล็ก
/// ไม่ใช่แค่เส้นด้ายหรือ noise ไม่กี่พิกเซล
int photoSampleRadius(int width, int height) =>
    math.max(7, (math.min(width, height) * 0.006).round());

/// สีเด่นรอบจุดที่ผู้ใช้แตะบนภาพถ่าย (พิกัดสัดส่วน 0..1)
///
/// ต่างจาก [samplePatchAt] ตรงที่ไม่เฉลี่ยข้ามขอบวัตถุ
/// อ่านพิกเซลอย่างเดียว ไม่แก้ไขภาพต้นฉบับ
RgbSample sampleDominantAt(img.Image image, double fx, double fy) {
  if (image.width == 0 || image.height == 0) {
    throw ArgumentError('ภาพว่าง');
  }
  final cx = (fx.clamp(0.0, 1.0) * (image.width - 1)).round();
  final cy = (fy.clamp(0.0, 1.0) * (image.height - 1)).round();
  final radius = photoSampleRadius(image.width, image.height);
  final maxValue = image.maxChannelValue;
  final side = 2 * radius + 1;
  final rgb = Uint8List(side * side * 3);
  final weights = Int32List(side * side);
  var n = 0;
  for (var dy = -radius; dy <= radius; dy++) {
    final y = cy + dy;
    if (y < 0 || y >= image.height) continue;
    for (var dx = -radius; dx <= radius; dx++) {
      final x = cx + dx;
      final d2 = dx * dx + dy * dy;
      if (x < 0 || x >= image.width || d2 > radius * radius) continue;
      final p = image.getPixel(x, y);
      rgb[n * 3] = _channel(p.r, maxValue);
      rgb[n * 3 + 1] = _channel(p.g, maxValue);
      rgb[n * 3 + 2] = _channel(p.b, maxValue);
      weights[n] = centerWeight(math.sqrt(d2).round(), radius);
      n++;
    }
  }
  return DominantPatchFinder().find(rgb, weights, n);
}
