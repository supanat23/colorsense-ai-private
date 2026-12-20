// สร้างเฟรมภาพสดปลอม (YUV420 / NV21 / BGRA8888) สำหรับเทสต์โหมดสีสด
import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/live_frame.dart';

int _c(double v) => v.round().clamp(0, 255);

/// RGB → YUV แบบ BT.601 full range (ตรงข้ามกับ yuvToRgb)
(int, int, int) rgbToYuv(int r, int g, int b) => (
  _c(0.299 * r + 0.587 * g + 0.114 * b),
  _c(-0.168736 * r - 0.331264 * g + 0.5 * b + 128),
  _c(0.5 * r - 0.418688 * g - 0.081312 * b + 128),
);

typedef RgbAt = (int, int, int) Function(int x, int y);

/// เฟรม BGRA ที่มี padding ท้ายแถว [padding] ไบต์
LiveFrame bgraFrame(
  int width,
  int height,
  RgbAt rgbAt, {
  int padding = 16,
  int rotation = 0,
}) {
  final stride = width * 4 + padding;
  final bytes = Uint8List(stride * height);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final (r, g, b) = rgbAt(x, y);
      final i = y * stride + x * 4;
      bytes[i] = b;
      bytes[i + 1] = g;
      bytes[i + 2] = r;
      bytes[i + 3] = 255;
    }
  }
  return LiveFrame(
    width: width,
    height: height,
    format: LiveFrameFormat.bgra8888,
    rotation: rotation,
    planes: [LivePlane(bytes: bytes, bytesPerRow: stride, bytesPerPixel: 4)],
  );
}

/// เฟรม YUV420 แบบ 3 plane ([interleaved] = U/V pixelStride 2 แบบที่ Android ส่งบ่อย)
/// มี padding ท้ายแถวเพื่อทดสอบ row stride
LiveFrame yuvFrame(
  int width,
  int height,
  RgbAt rgbAt, {
  bool interleaved = true,
  int padding = 8,
  int rotation = 0,
}) {
  final yStride = width + padding;
  final yBytes = Uint8List(yStride * height);
  final cw = (width + 1) ~/ 2, ch = (height + 1) ~/ 2;
  final px = interleaved ? 2 : 1;
  final cStride = cw * px + padding;
  final uBytes = Uint8List(cStride * ch);
  final vBytes = Uint8List(cStride * ch);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final (r, g, b) = rgbAt(x, y);
      final (yy, u, v) = rgbToYuv(r, g, b);
      yBytes[y * yStride + x] = yy;
      if (x.isEven && y.isEven) {
        final i = (y >> 1) * cStride + (x >> 1) * px;
        uBytes[i] = u;
        vBytes[i] = v;
        if (interleaved) {
          // Android: plane U และ V ชี้บัฟเฟอร์เดียวกันแบบสลับ ใส่ค่าคู่ให้สมจริง
          if (i + 1 < uBytes.length) uBytes[i + 1] = v;
          if (i + 1 < vBytes.length) vBytes[i + 1] = u;
        }
      }
    }
  }
  return LiveFrame(
    width: width,
    height: height,
    format: LiveFrameFormat.yuv420,
    rotation: rotation,
    planes: [
      LivePlane(bytes: yBytes, bytesPerRow: yStride, bytesPerPixel: 1),
      LivePlane(bytes: uBytes, bytesPerRow: cStride, bytesPerPixel: px),
      LivePlane(bytes: vBytes, bytesPerRow: cStride, bytesPerPixel: px),
    ],
  );
}

/// เฟรม NV21 (plane Y + plane VU สลับกัน)
LiveFrame nv21Frame(int width, int height, RgbAt rgbAt) {
  final yBytes = Uint8List(width * height);
  final cw = (width + 1) ~/ 2, ch = (height + 1) ~/ 2;
  final vu = Uint8List(cw * 2 * ch);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final (r, g, b) = rgbAt(x, y);
      final (yy, u, v) = rgbToYuv(r, g, b);
      yBytes[y * width + x] = yy;
      if (x.isEven && y.isEven) {
        final i = (y >> 1) * cw * 2 + (x >> 1) * 2;
        vu[i] = v;
        vu[i + 1] = u;
      }
    }
  }
  return LiveFrame(
    width: width,
    height: height,
    format: LiveFrameFormat.nv21,
    planes: [
      LivePlane(bytes: yBytes, bytesPerRow: width),
      LivePlane(bytes: vu, bytesPerRow: cw * 2, bytesPerPixel: 2),
    ],
  );
}

RgbAt solid(int r, int g, int b) =>
    (_, _) => (r, g, b);

/// เฟรมสีเดียวแบบ BGRA ขนาดเล็ก (ใช้ในเทสต์หน้าจอ)
LiveFrame solidFrame(int r, int g, int b) => bgraFrame(64, 48, solid(r, g, b));
