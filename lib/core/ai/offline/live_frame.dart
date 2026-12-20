import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart' show immutable;

import 'pixel_sampler.dart';

/// รูปแบบพิกเซลของเฟรมภาพสดจากกล้อง
enum LiveFrameFormat {
  /// YUV 4:2:0 แบบ 3 plane (Y, U, V) ของ Android (YUV_420_888)
  /// plane U/V อาจเป็นแบบสลับกัน (pixelStride 2) ก็ได้
  yuv420,

  /// NV21: plane Y แล้วตามด้วย plane VU สลับกัน (Android)
  nv21,

  /// BGRA 8 บิตต่อช่อง 1 plane (iOS)
  bgra8888,
}

/// plane หนึ่งของเฟรม (แยกจากแพ็กเกจกล้อง เพื่อให้เทสต์ส่งเฟรมปลอมได้)
@immutable
class LivePlane {
  const LivePlane({
    required this.bytes,
    required this.bytesPerRow,
    this.bytesPerPixel,
  });

  final Uint8List bytes;

  /// จำนวนไบต์ต่อแถว (row stride) อาจมากกว่าความกว้างเพราะมี padding
  final int bytesPerRow;

  /// ระยะห่างระหว่างพิกเซลติดกันในแถว (pixel stride) null = 1
  final int? bytesPerPixel;
}

/// เฟรมภาพสดหนึ่งเฟรมจากกล้อง ในทิศทางของเซนเซอร์ (ยังไม่หมุน)
@immutable
class LiveFrame {
  const LiveFrame({
    required this.width,
    required this.height,
    required this.format,
    required this.planes,
    this.rotation = 0,
  });

  /// ขนาดของภาพในทิศทางของเซนเซอร์
  final int width;
  final int height;
  final LiveFrameFormat format;
  final List<LivePlane> planes;

  /// องศาที่ต้องหมุนตามเข็มนาฬิกาให้ภาพตั้งตรงตรงกับภาพสดบนจอ
  /// (sensor orientation: 0, 90, 180 หรือ 270)
  final int rotation;
}

/// ขนาดพื้นที่วัดสีสด เป็นสัดส่วนของด้านสั้นของภาพ (2.5%)
const double liveSampleFraction = 0.025;

/// ด้านของพื้นที่วัด (จำนวนพิกเซล เป็นเลขคี่ อย่างน้อย 3)
int liveSampleSide(
  int width,
  int height, {
  double fraction = liveSampleFraction,
}) {
  final side = (math.min(width, height) * fraction).round();
  final odd = side.isEven ? side + 1 : side;
  return math.max(3, odd);
}

/// แปลงจุด ([fx], [fy]) บนภาพที่ตั้งตรงแล้ว (สัดส่วน 0..1)
/// เป็นจุดบนภาพดิบของเซนเซอร์ที่ยังไม่หมุน (สัดส่วน 0..1)
///
/// ภาพดิบต้องหมุนตามเข็ม [rotation] องศาให้ตั้งตรง
(double, double) uprightToSensor(double fx, double fy, int rotation) {
  switch (((rotation % 360) + 360) % 360) {
    case 90:
      return (fy, 1 - fx);
    case 180:
      return (1 - fx, 1 - fy);
    case 270:
      return (1 - fy, fx);
    default:
      return (fx, fy);
  }
}

int _clamp255(double v) => v < 0 ? 0 : (v > 255 ? 255 : v.round());

/// แปลง YUV (BT.601 แบบ full range ตามที่กล้องมือถือส่งมา) เป็น RGB
(int, int, int) yuvToRgb(int y, int u, int v) {
  final d = u - 128;
  final e = v - 128;
  return (
    _clamp255(y + 1.402 * e),
    _clamp255(y - 0.344136 * d - 0.714136 * e),
    _clamp255(y + 1.772 * d),
  );
}

/// ค่าเฉลี่ย RGB ของพื้นที่สี่เหลี่ยมจัตุรัสรอบจุดเล็งบนเฟรมภาพสด
///
/// - ([fx], [fy]) คือจุดบนภาพสดที่ผู้ใช้เห็น (ตั้งตรงแล้ว) ค่าเริ่มต้นคือกลางจอ
///   ซึ่งเป็นตำแหน่งของเป้าเล็ง (ภาพสดแสดงแบบ cover จึงกลางจอ = กลางภาพ)
/// - อ่านค่าเฉพาะพื้นที่เล็ก ๆ ไม่แปลงทั้งเฟรม จึงทำในเธรดหลักได้
/// - ตัดพิกเซลสว่างสุด/มืดสุดออกฝั่งละ [trimFraction] เหมือน [samplePatch]
/// - คืน null ถ้าเฟรมไม่ครบหรืออ่านไม่ได้
RgbSample? sampleLiveFrame(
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

  final read = _reader(frame);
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
img.Image? liveFrameToImage(LiveFrame frame, {int size = 224}) {
  final w = frame.width;
  final h = frame.height;
  if (w <= 0 || h <= 0 || size <= 0 || frame.planes.isEmpty) return null;
  final read = _reader(frame);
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

typedef _PixelReader = (int, int, int) Function(int x, int y);

_PixelReader? _reader(LiveFrame frame) {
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
        if (p.length == 2) return _semiPlanar(p[0], p[1], vFirst: false);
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
      if (p.length >= 2) return _semiPlanar(p[0], p[1], vFirst: true);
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

_PixelReader _semiPlanar(LivePlane yp, LivePlane uv, {required bool vFirst}) {
  final yStride = yp.bytesPerRow;
  final uvStride = uv.bytesPerRow;
  return (x, y) {
    final yv = yp.bytes[y * yStride + x];
    final i = (y >> 1) * uvStride + (x >> 1) * 2;
    final a = uv.bytes[i], b = uv.bytes[i + 1];
    return vFirst ? yuvToRgb(yv, b, a) : yuvToRgb(yv, a, b);
  };
}
