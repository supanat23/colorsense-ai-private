import 'package:image/image.dart' as img;

import 'color_math.dart';
import 'pixel_sampler.dart';

/// ผลการหาสีเด่น
class DominantColor {
  const DominantColor(this.sample, this.share);

  /// สีเฉลี่ยของกลุ่มที่ใหญ่ที่สุด
  final RgbSample sample;

  /// สัดส่วนพิกเซลของกลุ่มนี้ในกรอบ (0..1)
  final double share;
}

/// หาสีเด่นในกรอบกลางภาพด้วย k-means (k = [k]) บนภาพที่ย่อขนาด
///
/// - [box] สัดส่วนความกว้าง/สูงของกรอบกลาง (0.5 = ครึ่งกลางภาพ)
/// - จัดกลุ่มในพื้นที่ CIELAB เพื่อให้ใกล้การรับรู้ของคน
/// - จุดเริ่มต้นเลือกจากควอนไทล์ของความสว่าง ผลจึงเหมือนเดิมทุกครั้ง
/// - copyCrop/copyResize สร้างภาพใหม่ ภาพต้นฉบับไม่ถูกแก้ไข
DominantColor dominantColor(
  img.Image image, {
  double box = 0.5,
  int maxSide = 96,
  int k = 3,
  int iterations = 12,
}) {
  final w = (image.width * box).round().clamp(1, image.width);
  final h = (image.height * box).round().clamp(1, image.height);
  var region = img.copyCrop(
    image,
    x: (image.width - w) ~/ 2,
    y: (image.height - h) ~/ 2,
    width: w,
    height: h,
  );
  if (region.width > maxSide || region.height > maxSide) {
    region = region.width >= region.height
        ? img.copyResize(
            region,
            width: maxSide,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            region,
            height: maxSide,
            interpolation: img.Interpolation.average,
          );
  }

  final rgb = <(int, int, int)>[];
  final labs = <Lab>[];
  for (final p in region) {
    final c = (p.r.toInt(), p.g.toInt(), p.b.toInt());
    rgb.add(c);
    labs.add(rgbToLab(c.$1, c.$2, c.$3));
  }
  final n = labs.length;
  final clusters = k.clamp(1, n);

  // เริ่มจากควอนไทล์ของความสว่าง
  final byL = List<int>.generate(n, (i) => i)
    ..sort((a, b) => labs[a].l.compareTo(labs[b].l));
  var centers = [
    for (var c = 0; c < clusters; c++)
      labs[byL[((2 * c + 1) * n) ~/ (2 * clusters)]],
  ];
  final assign = List<int>.filled(n, 0);

  for (var it = 0; it < iterations; it++) {
    var changed = false;
    for (var i = 0; i < n; i++) {
      var best = 0;
      var bestD = double.infinity;
      for (var c = 0; c < centers.length; c++) {
        final d = _dist2(labs[i], centers[c]);
        if (d < bestD) {
          bestD = d;
          best = c;
        }
      }
      if (assign[i] != best) {
        assign[i] = best;
        changed = true;
      }
    }
    final sums = List.generate(centers.length, (_) => [0.0, 0.0, 0.0, 0.0]);
    for (var i = 0; i < n; i++) {
      final s = sums[assign[i]];
      s[0] += labs[i].l;
      s[1] += labs[i].a;
      s[2] += labs[i].b;
      s[3] += 1;
    }
    centers = [
      for (var c = 0; c < centers.length; c++)
        sums[c][3] == 0
            ? centers[c]
            : Lab(
                sums[c][0] / sums[c][3],
                sums[c][1] / sums[c][3],
                sums[c][2] / sums[c][3],
              ),
    ];
    if (!changed && it > 0) break;
  }

  final counts = List<int>.filled(centers.length, 0);
  for (final a in assign) {
    counts[a]++;
  }
  var largest = 0;
  for (var c = 1; c < counts.length; c++) {
    if (counts[c] > counts[largest]) largest = c;
  }
  var r = 0, g = 0, b = 0;
  for (var i = 0; i < n; i++) {
    if (assign[i] != largest) continue;
    r += rgb[i].$1;
    g += rgb[i].$2;
    b += rgb[i].$3;
  }
  final count = counts[largest];
  return DominantColor(
    RgbSample(
      (r / count).round(),
      (g / count).round(),
      (b / count).round(),
      pixelCount: count,
    ),
    count / n,
  );
}

double _dist2(Lab x, Lab y) {
  final dl = x.l - y.l, da = x.a - y.a, db = x.b - y.b;
  return dl * dl + da * da + db * db;
}
