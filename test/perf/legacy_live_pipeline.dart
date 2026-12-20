// โค้ดเดิมก่อนปรับความเร็ว (คัดลอกจาก lib/core/ai/offline/live_frame.dart ที่ commit e4cc01d)
// ใช้เป็นค่าอ้างอิง: ผลของโค้ดใหม่ต้องเท่าเดิม และใช้วัดเวลาก่อน/หลังใน benchmark
// ignore_for_file: prefer_function_declarations_over_variables
import 'dart:math' as math;

import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:image/image.dart' as img;

/// ค่าเฉลี่ย RGB ของพื้นที่สี่เหลี่ยมจัตุรัสรอบจุดเล็งบนเฟรมภาพสด
///
/// - ([fx], [fy]) คือจุดบนภาพสดที่ผู้ใช้เห็น (ตั้งตรงแล้ว) ค่าเริ่มต้นคือกลางจอ
///   ซึ่งเป็นตำแหน่งของเป้าเล็ง (ภาพสดแสดงแบบ cover จึงกลางจอ = กลางภาพ)
/// - อ่านค่าเฉพาะพื้นที่เล็ก ๆ ไม่แปลงทั้งเฟรม จึงทำในเธรดหลักได้
/// - ตัดพิกเซลสว่างสุด/มืดสุดออกฝั่งละ [trimFraction] เหมือน [samplePatch]
/// - คืน null ถ้าเฟรมไม่ครบหรืออ่านไม่ได้
RgbSample? legacySampleLiveFrame(
  LiveFrame frame, {
  double fx = 0.5,
  double fy = 0.5,
  double fraction = liveSampleFraction,
  double trimFraction = 0.1,
}) {
  final w = frame.width;
  final h = frame.height;
  if (w <= 0 || h <= 0 || frame.planes.isEmpty) return null;
  final (sx, sy) = uprightToSensor(
    fx.clamp(0.0, 1.0),
    fy.clamp(0.0, 1.0),
    frame.rotation,
  );
  final cx = (sx * (w - 1)).round();
  final cy = (sy * (h - 1)).round();
  final half = liveSampleSide(w, h, fraction: fraction) ~/ 2;
  final x0 = math.max(0, cx - half);
  final x1 = math.min(w - 1, cx + half);
  final y0 = math.max(0, cy - half);
  final y1 = math.min(h - 1, cy + half);

  final read = _legacyReader(frame);
  if (read == null) return null;

  final pixels = <(int, int, int, double)>[];
  try {
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final (r, g, b) = read(x, y);
        pixels.add((r, g, b, 0.2126 * r + 0.7152 * g + 0.0722 * b));
      }
    }
  } on RangeError {
    return null; // buffer สั้นกว่าที่ stride บอก
  }
  if (pixels.isEmpty) return null;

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

/// ตัดสี่เหลี่ยมจัตุรัสกลางภาพ (เต็มด้านสั้น) ของเฟรมภาพสดแบบตั้งตรงแล้ว
/// ย่อเป็นภาพ RGB ขนาด [size] x [size] ด้วยการเลือกพิกเซล (nearest)
///
/// ใช้ส่งให้โมเดลจำแนกภาพ (เช่น โมเดลไฟจราจร) ซึ่งตัดกลางภาพแบบเดียวกัน
/// อ่านเฟรมอย่างเดียว ไม่แก้ไขพิกเซลของเฟรม คืน null ถ้าเฟรมไม่ครบหรืออ่านไม่ได้
img.Image? legacyLiveFrameToImage(LiveFrame frame, {int size = 224}) {
  final w = frame.width;
  final h = frame.height;
  if (w <= 0 || h <= 0 || size <= 0 || frame.planes.isEmpty) return null;
  final read = _legacyReader(frame);
  if (read == null) return null;
  // ด้านสั้นเท่ากันทั้งภาพดิบและภาพที่หมุนแล้ว
  final side = math.min(w, h);
  final rotated = frame.rotation % 180 != 0;
  final uprightW = rotated ? h : w;
  final uprightH = rotated ? w : h;
  final out = img.Image(width: size, height: size);
  try {
    for (var oy = 0; oy < size; oy++) {
      for (var ox = 0; ox < size; ox++) {
        // จุดบนภาพตั้งตรง (สัดส่วน) ภายในสี่เหลี่ยมจัตุรัสกลางภาพ
        final ux = (ox + 0.5) / size;
        final uy = (oy + 0.5) / size;
        final fx = (uprightW - side) / 2 / uprightW + ux * side / uprightW;
        final fy = (uprightH - side) / 2 / uprightH + uy * side / uprightH;
        final (sx, sy) = uprightToSensor(fx, fy, frame.rotation);
        final x = (sx * w).floor().clamp(0, w - 1);
        final y = (sy * h).floor().clamp(0, h - 1);
        final (r, g, b) = read(x, y);
        out.setPixelRgb(ox, oy, r, g, b);
      }
    }
  } on RangeError {
    return null; // buffer สั้นกว่าที่ stride บอก
  }
  return out;
}

typedef _LegacyPixelReader = (int, int, int) Function(int x, int y);

_LegacyPixelReader? _legacyReader(LiveFrame frame) {
  final p = frame.planes;
  switch (frame.format) {
    case LiveFrameFormat.bgra8888:
      final plane = p[0];
      final stride = plane.bytesPerRow;
      final px = plane.bytesPerPixel ?? 4;
      final bytes = plane.bytes;
      return (x, y) {
        final i = y * stride + x * px;
        return (bytes[i + 2], bytes[i + 1], bytes[i]);
      };
    case LiveFrameFormat.yuv420:
      if (p.length < 3) {
        // บางเครื่องส่ง Y + UV สลับกัน 2 plane (NV12)
        if (p.length == 2) return _legacySemiPlanar(p[0], p[1], vFirst: false);
        return null;
      }
      final yp = p[0], up = p[1], vp = p[2];
      final yStride = yp.bytesPerRow;
      final yPx = yp.bytesPerPixel ?? 1;
      final uStride = up.bytesPerRow;
      final uPx = up.bytesPerPixel ?? 1;
      final vStride = vp.bytesPerRow;
      final vPx = vp.bytesPerPixel ?? 1;
      return (x, y) {
        final yv = yp.bytes[y * yStride + x * yPx];
        final cx = x >> 1, cy = y >> 1;
        final u = up.bytes[cy * uStride + cx * uPx];
        final v = vp.bytes[cy * vStride + cx * vPx];
        return yuvToRgb(yv, u, v);
      };
    case LiveFrameFormat.nv21:
      if (p.length >= 2) return _legacySemiPlanar(p[0], p[1], vFirst: true);
      // plane เดียว: Y ตามด้วย VU ต่อกันในบัฟเฟอร์เดียว
      final plane = p[0];
      final stride = plane.bytesPerRow;
      final uvOffset = stride * frame.height;
      final bytes = plane.bytes;
      return (x, y) {
        final yv = bytes[y * stride + x];
        final i = uvOffset + (y >> 1) * stride + (x >> 1) * 2;
        return yuvToRgb(yv, bytes[i + 1], bytes[i]);
      };
  }
}

_LegacyPixelReader _legacySemiPlanar(
  LivePlane yp,
  LivePlane uv, {
  required bool vFirst,
}) {
  final yStride = yp.bytesPerRow;
  final uvStride = uv.bytesPerRow;
  return (x, y) {
    final yv = yp.bytes[y * yStride + x];
    final i = (y >> 1) * uvStride + (x >> 1) * 2;
    final a = uv.bytes[i], b = uv.bytes[i + 1];
    return vFirst ? yuvToRgb(yv, b, a) : yuvToRgb(yv, a, b);
  };
}
