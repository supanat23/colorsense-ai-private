import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show immutable;

import '../../../core/ai/offline/hsv.dart';
import 'traffic_signal_classifier.dart';

/// ดวงไฟที่ติดอยู่ซึ่งหาเจอในภาพ (กลุ่มพิกเซลสว่าง อิ่มตัว และ hue ตรงสีเป้า)
@immutable
class LitBlob {
  const LitBlob({
    required this.signal,
    required this.cx,
    required this.cy,
    required this.radius,
    required this.share,
    required this.cells,
  });

  final TrafficSignal signal;

  /// จุดกลางของดวงไฟ สัดส่วน 0..1 ของภาพที่ส่งเข้ามา (ตั้งตรงแล้ว)
  final double cx;
  final double cy;

  /// รัศมีโดยประมาณ สัดส่วนของด้านของภาพที่ส่งเข้ามา
  final double radius;

  /// สัดส่วนของพิกเซลสีเป้าทั้งภาพที่อยู่ในกลุ่มนี้ (1 = มีกลุ่มเดียว)
  final double share;

  /// จำนวนช่องกริดในกลุ่ม
  final int cells;
}

/// หาดวงไฟสี [target] ที่ติดอยู่ในภาพ RGB จัตุรัส [size] x [size] ([rgb] ทีละแถว)
///
/// อ่านเป็นกริดหยาบ (ทุก [step] พิกเซล) ใช้เกณฑ์ "สว่าง + อิ่มตัว + ช่วง hue"
/// เดียวกับ [TrafficSignalClassifier] แล้วหากลุ่มที่ติดกันใหญ่ที่สุด (8 ทิศ)
///
/// คืน null (ไม่เดาตำแหน่ง) เมื่อข้อมูลไม่พอให้เชื่อ:
/// - กลุ่มเล็กกว่า [minCells] ช่อง
/// - มีสีเป้าหลายกลุ่มพอ ๆ กัน (กลุ่มใหญ่สุดมีไม่ถึง [minShare] ของทั้งหมด)
/// - กลุ่มใหญ่เกิน [maxSpan] ของด้านภาพ (เช่น ผนังสีแดง ป้ายโฆษณา)
/// - กลุ่มไม่กระชับ (เต็มกรอบล้อมรอบไม่ถึง [minFill]) เช่น เส้นหรือขอบวัตถุ
LitBlob? findLitBlob(
  Uint8List rgb,
  int size,
  TrafficSignal target, {
  int step = 4,
  int minCells = 3,
  double minShare = 0.6,
  double maxSpan = 0.5,
  double minFill = 0.35,
}) {
  if (target == TrafficSignal.unknown || size <= 0) return null;
  final g = size ~/ step;
  if (g <= 0 || rgb.length < size * size * 3) return null;
  final mask = Uint8List(g * g);
  var total = 0;
  for (var gy = 0; gy < g; gy++) {
    final y = gy * step + step ~/ 2;
    for (var gx = 0; gx < g; gx++) {
      final x = gx * step + step ~/ 2;
      final o = (y * size + x) * 3;
      final hsv = Hsv.fromRgb(rgb[o], rgb[o + 1], rgb[o + 2]);
      if (hsv.s < TrafficSignalClassifier.minSaturation ||
          hsv.v < TrafficSignalClassifier.minValue ||
          TrafficSignalClassifier.hueClass(hsv.h) != target) {
        continue;
      }
      mask[gy * g + gx] = 1;
      total++;
    }
  }
  if (total < minCells) return null;

  // กลุ่มที่ติดกันใหญ่ที่สุด (flood fill ด้วย stack ไม่เรียกซ้ำ)
  final stack = Int32List(g * g);
  var bestCells = 0, bx0 = 0, by0 = 0, bx1 = 0, by1 = 0;
  for (var start = 0; start < g * g; start++) {
    if (mask[start] != 1) continue;
    var sp = 0, cells = 0;
    var x0 = g, y0 = g, x1 = -1, y1 = -1;
    stack[sp++] = start;
    mask[start] = 2;
    while (sp > 0) {
      final i = stack[--sp];
      final cx = i % g, cy = i ~/ g;
      cells++;
      if (cx < x0) x0 = cx;
      if (cx > x1) x1 = cx;
      if (cy < y0) y0 = cy;
      if (cy > y1) y1 = cy;
      for (var dy = -1; dy <= 1; dy++) {
        final ny = cy + dy;
        if (ny < 0 || ny >= g) continue;
        for (var dx = -1; dx <= 1; dx++) {
          final nx = cx + dx;
          if (nx < 0 || nx >= g) continue;
          final j = ny * g + nx;
          if (mask[j] == 1) {
            mask[j] = 2;
            stack[sp++] = j;
          }
        }
      }
    }
    if (cells > bestCells) {
      bestCells = cells;
      bx0 = x0;
      by0 = y0;
      bx1 = x1;
      by1 = y1;
    }
  }
  if (bestCells < minCells) return null;
  final share = bestCells / total;
  final bw = bx1 - bx0 + 1, bh = by1 - by0 + 1;
  final span = math.max(bw, bh) / g;
  final fill = bestCells / (bw * bh);
  if (share < minShare || span > maxSpan || fill < minFill) return null;
  return LitBlob(
    signal: target,
    cx: (bx0 + bx1 + 1) / 2 / g,
    cy: (by0 + by1 + 1) / 2 / g,
    radius: span / 2,
    share: share,
    cells: bestCells,
  );
}
