import 'dart:isolate';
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
  /// (0, 90, 180 หรือ 270 คิดจากทิศของเซนเซอร์และทิศที่ถือเครื่อง)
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

/// อ่านสี RGB ของพิกเซล ([xs][i], [ys][i]) บนเฟรมดิบ (พิกัดเซนเซอร์) ทีละจุด
/// เขียนลง [out] ตำแหน่ง i*3 (R, G, B) สำหรับ i = 0 ถึง [count]-1
///
/// วนอ่านตามรูปแบบเฟรมโดยตรง ไม่สร้าง closure หรือ record ต่อพิกเซล
/// อ่านเฟรมอย่างเดียว คืน false ถ้าเฟรมไม่ครบ (buffer สั้นกว่าที่ stride บอก)
/// หรือรูปแบบไม่รองรับ
bool readLivePixels(
  LiveFrame frame,
  Int32List xs,
  Int32List ys,
  int count,
  Uint8List out,
) {
  final p = frame.planes;
  if (p.isEmpty) return false;
  try {
    switch (frame.format) {
      case LiveFrameFormat.bgra8888:
        final bytes = p[0].bytes;
        final stride = p[0].bytesPerRow;
        final px = p[0].bytesPerPixel ?? 4;
        for (var i = 0, o = 0; i < count; i++, o += 3) {
          final j = ys[i] * stride + xs[i] * px;
          out[o] = bytes[j + 2];
          out[o + 1] = bytes[j + 1];
          out[o + 2] = bytes[j];
        }
        return true;
      case LiveFrameFormat.yuv420:
        if (p.length == 2) {
          // บางเครื่องส่ง Y + UV สลับกัน 2 plane (NV12)
          return _readSemiPlanar(p[0], p[1], false, xs, ys, count, out);
        }
        if (p.length < 3) return false;
        final yb = p[0].bytes, ub = p[1].bytes, vb = p[2].bytes;
        final yStride = p[0].bytesPerRow, yPx = p[0].bytesPerPixel ?? 1;
        final uStride = p[1].bytesPerRow, uPx = p[1].bytesPerPixel ?? 1;
        final vStride = p[2].bytesPerRow, vPx = p[2].bytesPerPixel ?? 1;
        for (var i = 0, o = 0; i < count; i++, o += 3) {
          final x = xs[i], y = ys[i];
          final cx = x >> 1, cy = y >> 1;
          _yuvInto(
            yb[y * yStride + x * yPx],
            ub[cy * uStride + cx * uPx],
            vb[cy * vStride + cx * vPx],
            out,
            o,
          );
        }
        return true;
      case LiveFrameFormat.nv21:
        if (p.length >= 2) {
          return _readSemiPlanar(p[0], p[1], true, xs, ys, count, out);
        }
        // plane เดียว: Y ตามด้วย VU ต่อกันในบัฟเฟอร์เดียว
        final bytes = p[0].bytes;
        final stride = p[0].bytesPerRow;
        final uvOffset = stride * frame.height;
        for (var i = 0, o = 0; i < count; i++, o += 3) {
          final x = xs[i], y = ys[i];
          final j = uvOffset + (y >> 1) * stride + (x >> 1) * 2;
          _yuvInto(bytes[y * stride + x], bytes[j + 1], bytes[j], out, o);
        }
        return true;
    }
  } on RangeError {
    return false;
  }
}

bool _readSemiPlanar(
  LivePlane yp,
  LivePlane uv,
  bool vFirst,
  Int32List xs,
  Int32List ys,
  int count,
  Uint8List out,
) {
  final yb = yp.bytes, cb = uv.bytes;
  final yStride = yp.bytesPerRow, uvStride = uv.bytesPerRow;
  for (var i = 0, o = 0; i < count; i++, o += 3) {
    final x = xs[i], y = ys[i];
    final j = (y >> 1) * uvStride + (x >> 1) * 2;
    final a = cb[j], b = cb[j + 1];
    _yuvInto(yb[y * yStride + x], vFirst ? b : a, vFirst ? a : b, out, o);
  }
  return true;
}

/// สูตรเดียวกับ [yuvToRgb] แต่เขียนลงบัฟเฟอร์ตรง ๆ
void _yuvInto(int y, int u, int v, Uint8List out, int o) {
  final d = u - 128;
  final e = v - 128;
  out[o] = _clamp255(y + 1.402 * e);
  out[o + 1] = _clamp255(y - 0.344136 * d - 0.714136 * e);
  out[o + 2] = _clamp255(y + 1.772 * d);
}

/// ค่าเฉลี่ย RGB ของพื้นที่สี่เหลี่ยมจัตุรัสรอบจุดเล็งบนเฟรมภาพสด
///
/// - ([fx], [fy]) คือจุดบนภาพสดที่ผู้ใช้เห็น (ตั้งตรงแล้ว) ค่าเริ่มต้นคือกลางจอ
///   ซึ่งเป็นตำแหน่งของเป้าเล็ง (ภาพสดแสดงแบบ cover จึงกลางจอ = กลางภาพ)
/// - อ่านค่าเฉพาะพื้นที่เล็ก ๆ (~2.5% ของด้านสั้น ไม่เกินราว 700 จุด) ไม่แปลงทั้งเฟรม
///   ใช้ typed array และเรียงด้วยคีย์จำนวนเต็ม จึงเร็วพอสำหรับเธรดหลัก
///   (การคัดลอกทั้งเฟรมไปอีก isolate แพงกว่าการอ่านพื้นที่เล็ก ๆ นี้)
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
  final n = (x1 - x0 + 1) * (y1 - y0 + 1);
  if (n <= 0) return null;

  final xs = Int32List(n), ys = Int32List(n);
  var i = 0;
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++, i++) {
      xs[i] = x;
      ys[i] = y;
    }
  }
  final rgb = Uint8List(n * 3);
  if (!readLivePixels(frame, xs, ys, n, rgb)) return null;

  // เรียงตามความสว่าง (Rec.709 ×10000 เป็นจำนวนเต็ม) โดยฝังลำดับพิกเซลไว้ในบิตล่าง
  final keys = List<int>.filled(n, 0);
  for (var k = 0, o = 0; k < n; k++, o += 3) {
    final luma = 2126 * rgb[o] + 7152 * rgb[o + 1] + 722 * rgb[o + 2];
    keys[k] = luma * _indexSpan + k;
  }
  keys.sort();
  final trim = (n * trimFraction).floor();
  var sr = 0, sg = 0, sb = 0;
  for (var k = trim; k < n - trim; k++) {
    final o = (keys[k] % _indexSpan) * 3;
    sr += rgb[o];
    sg += rgb[o + 1];
    sb += rgb[o + 2];
  }
  final kept = n - 2 * trim;
  return RgbSample(
    (sr / kept).round(),
    (sg / kept).round(),
    (sb / kept).round(),
    pixelCount: kept,
  );
}

/// ตัวคูณที่ใช้ฝังลำดับพิกเซลในคีย์เรียง (พื้นที่วัดไม่เกินหนึ่งล้านจุด)
const int _indexSpan = 1 << 20;

/// ย่อสี่เหลี่ยมจัตุรัสกลางภาพ (เต็มด้านสั้น) ของเฟรมภาพสดแบบตั้งตรงแล้ว
/// เป็นภาพ RGB ขนาด [size] x [size] ด้วยการเลือกพิกเซล (nearest)
///
/// สร้างครั้งเดียวแล้วใช้ซ้ำทุกเฟรม: เก็บตารางพิกัดเซนเซอร์ของทุกจุดไว้
/// (คำนวณใหม่เฉพาะเมื่อขนาดเฟรมหรือการหมุนเปลี่ยน) และเขียนผลลงบัฟเฟอร์เดิม
/// ไม่จองหน่วยความจำใหม่ต่อเฟรม อ่านเฟรมอย่างเดียว ไม่แก้ไขพิกเซลของเฟรม
class LiveSquareSampler {
  LiveSquareSampler(this.size)
    : assert(size > 0),
      rgb = Uint8List(size * size * 3),
      _xs = Int32List(size * size),
      _ys = Int32List(size * size);

  final int size;

  /// ผลล่าสุด RGB ต่อเนื่องกันทีละแถว (ใช้ได้จนกว่าจะเรียก [sample] ครั้งถัดไป)
  final Uint8List rgb;

  final Int32List _xs;
  final Int32List _ys;
  int _w = -1, _h = -1, _rotation = -1;

  /// อ่านเฟรมลง [rgb] คืน false ถ้าเฟรมไม่ครบหรืออ่านไม่ได้
  bool sample(LiveFrame frame) {
    final w = frame.width;
    final h = frame.height;
    if (w <= 0 || h <= 0 || frame.planes.isEmpty) return false;
    if (w != _w || h != _h || frame.rotation != _rotation) {
      _layout(w, h, frame.rotation);
    }
    return readLivePixels(frame, _xs, _ys, size * size, rgb);
  }

  void _layout(int w, int h, int rotation) {
    // ด้านสั้นเท่ากันทั้งภาพดิบและภาพที่หมุนแล้ว
    final side = math.min(w, h);
    final rotated = rotation % 180 != 0;
    final uprightW = rotated ? h : w;
    final uprightH = rotated ? w : h;
    var i = 0;
    for (var oy = 0; oy < size; oy++) {
      for (var ox = 0; ox < size; ox++, i++) {
        // จุดบนภาพตั้งตรง (สัดส่วน) ภายในสี่เหลี่ยมจัตุรัสกลางภาพ
        final ux = (ox + 0.5) / size;
        final uy = (oy + 0.5) / size;
        final fx = (uprightW - side) / 2 / uprightW + ux * side / uprightW;
        final fy = (uprightH - side) / 2 / uprightH + uy * side / uprightH;
        final (sx, sy) = uprightToSensor(fx, fy, rotation);
        _xs[i] = (sx * w).floor().clamp(0, w - 1);
        _ys[i] = (sy * h).floor().clamp(0, h - 1);
      }
    }
    _w = w;
    _h = h;
    _rotation = rotation;
  }
}

/// ตัดสี่เหลี่ยมจัตุรัสกลางภาพ (เต็มด้านสั้น) ของเฟรมภาพสดแบบตั้งตรงแล้ว
/// ย่อเป็นภาพ RGB ขนาด [size] x [size] ด้วยการเลือกพิกเซล (nearest)
///
/// ใช้ส่งให้โมเดลจำแนกภาพ (เช่น โมเดลไฟจราจร) ซึ่งตัดกลางภาพแบบเดียวกัน
/// อ่านเฟรมอย่างเดียว ไม่แก้ไขพิกเซลของเฟรม คืน null ถ้าเฟรมไม่ครบหรืออ่านไม่ได้
/// (งานต่อเนื่องหลายเฟรมควรใช้ [LiveSquareSampler] ตัวเดียวซ้ำ)
img.Image? liveFrameToImage(LiveFrame frame, {int size = 224}) {
  if (size <= 0) return null;
  final sampler = LiveSquareSampler(size);
  if (!sampler.sample(frame)) return null;
  final out = img.Image(width: size, height: size);
  out.buffer.asUint8List().setAll(0, sampler.rgb);
  return out;
}

/// สำเนาของเฟรมภาพสดที่ส่งข้าม isolate ได้ (เฟรมจากกล้องใช้ได้เฉพาะใน callback)
///
/// คัดลอกเฉพาะสี่เหลี่ยมจัตุรัสกลางภาพ (ส่วนที่โมเดลใช้) ทีละแถวด้วย
/// [TransferableTypedData] (คัดลอกครั้งเดียวด้วยโค้ดเนทีฟ ไม่วนทีละพิกเซลใน Dart)
/// ตำแหน่งกลางภาพคงเดิมทุกองศาการหมุน จึงหมุน/ย่อภายหลังได้ด้วยวิธีเดิม
class LiveFramePacket {
  LiveFramePacket._({
    required this.width,
    required this.height,
    required this.sourceWidth,
    required this.sourceHeight,
    required this.format,
    required this.rotation,
    required this._planes,
    required this._rowBytes,
    required this._pixelStrides,
  });

  /// ขนาดของส่วนที่คัดลอก (พิกัดเซนเซอร์)
  final int width;
  final int height;

  /// ขนาดของเฟรมเต็มก่อนตัด (พิกัดเซนเซอร์)
  final int sourceWidth;
  final int sourceHeight;

  final LiveFrameFormat format;
  final int rotation;
  final List<TransferableTypedData> _planes;
  final List<int> _rowBytes;
  final List<int?> _pixelStrides;

  /// จำนวนไบต์ที่คัดลอก (ใช้วัดผล)
  int get byteCount {
    var n = 0;
    for (var i = 0; i < _rowBytes.length; i++) {
      n += _rowBytes[i] * _rows[i];
    }
    return n;
  }

  List<int> get _rows => [
    for (var i = 0; i < _rowBytes.length; i++)
      i == 0 || format == LiveFrameFormat.bgra8888 ? height : (height + 1) >> 1,
  ];

  /// คัดลอกสี่เหลี่ยมจัตุรัสกลางภาพของ [frame] คืน null ถ้ารูปแบบไม่รองรับ
  static LiveFramePacket? centerSquare(LiveFrame frame) {
    final w = frame.width, h = frame.height;
    final p = frame.planes;
    if (w <= 0 || h <= 0 || p.isEmpty) return null;
    final side = math.min(w, h);
    // เริ่มที่พิกัดคู่ เพื่อให้ plane สี (ครึ่งความละเอียด) ตรงกับ plane Y
    final x0 = ((w - side) ~/ 2) & ~1;
    final y0 = ((h - side) ~/ 2) & ~1;
    final cRows = (side + 1) >> 1;

    LiveFramePacket make(
      List<(LivePlane, int, int, int, int)>
      specs, // plane, row0, rows, byte0, len
      List<int?> pixelStrides,
    ) {
      final planes = <TransferableTypedData>[];
      final rowBytes = <int>[];
      for (final (plane, row0, rows, byte0, len) in specs) {
        planes.add(_copyRows(plane, row0, rows, byte0, len));
        rowBytes.add(len);
      }
      return LiveFramePacket._(
        width: side,
        height: side,
        sourceWidth: w,
        sourceHeight: h,
        format: frame.format,
        rotation: frame.rotation,
        planes: planes,
        rowBytes: rowBytes,
        pixelStrides: pixelStrides,
      );
    }

    switch (frame.format) {
      case LiveFrameFormat.bgra8888:
        final px = p[0].bytesPerPixel ?? 4;
        return make([(p[0], y0, side, x0 * px, side * px)], [px]);
      case LiveFrameFormat.yuv420:
        if (p.length == 2) {
          return make(
            [(p[0], y0, side, x0, side), (p[1], y0 >> 1, cRows, x0, cRows * 2)],
            [1, 2],
          );
        }
        if (p.length < 3) return null;
        final yPx = p[0].bytesPerPixel ?? 1;
        final uPx = p[1].bytesPerPixel ?? 1;
        final vPx = p[2].bytesPerPixel ?? 1;
        return make(
          [
            (p[0], y0, side, x0 * yPx, side * yPx),
            (p[1], y0 >> 1, cRows, (x0 >> 1) * uPx, cRows * uPx),
            (p[2], y0 >> 1, cRows, (x0 >> 1) * vPx, cRows * vPx),
          ],
          [yPx, uPx, vPx],
        );
      case LiveFrameFormat.nv21:
        if (p.length >= 2) {
          return make(
            [(p[0], y0, side, x0, side), (p[1], y0 >> 1, cRows, x0, cRows * 2)],
            [1, 2],
          );
        }
        // plane เดียว: แยก Y และ VU ออกเป็น 2 plane
        final stride = p[0].bytesPerRow;
        final vuRow0 = h + (y0 >> 1);
        return make(
          [
            (p[0], y0, side, x0, side),
            (
              LivePlane(bytes: p[0].bytes, bytesPerRow: stride),
              vuRow0,
              cRows,
              x0,
              cRows * 2,
            ),
          ],
          [1, 2],
        );
    }
  }

  /// คัดลอกแถว [row0] ถึง [row0]+[rows] ช่วงไบต์ [byte0] ยาว [len] ของแต่ละแถว
  /// แถวที่บัฟเฟอร์สั้นกว่า (แถวสุดท้ายของ plane สีบน Android) เติมศูนย์
  static TransferableTypedData _copyRows(
    LivePlane plane,
    int row0,
    int rows,
    int byte0,
    int len,
  ) {
    final src = plane.bytes;
    final stride = plane.bytesPerRow;
    final parts = <TypedData>[];
    for (var r = 0; r < rows; r++) {
      final start = (row0 + r) * stride + byte0;
      final end = start + len;
      if (end <= src.length) {
        parts.add(Uint8List.sublistView(src, start, end));
      } else {
        final avail = math.max(0, src.length - start);
        if (avail > 0) {
          parts.add(Uint8List.sublistView(src, start, start + avail));
        }
        parts.add(Uint8List(len - avail));
      }
    }
    return TransferableTypedData.fromList(parts);
  }

  /// เปิดสำเนาเป็นเฟรม (เรียกได้ครั้งเดียว ฝั่ง isolate ที่รับ)
  LiveFrame open() => LiveFrame(
    width: width,
    height: height,
    format: format,
    rotation: rotation,
    planes: [
      for (var i = 0; i < _planes.length; i++)
        LivePlane(
          bytes: _planes[i].materialize().asUint8List(),
          bytesPerRow: _rowBytes[i],
          bytesPerPixel: _pixelStrides[i],
        ),
    ],
  );
}
