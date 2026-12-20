// โหมดสีสด: อ่านสีจากเฟรมภาพสด (YUV420 / NV21 / BGRA8888) รอบจุดเล็ง
import 'dart:typed_data';

import 'package:colorsense_ai/core/ai/offline/live_frame.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../helpers.dart';
import '../live_frames.dart';

void main() {
  final classifier = loadTestClassifier();

  /// ผลของหน้าผลวิเคราะห์ (samplePatchAt บนภาพนิ่งสีเดียว) สำหรับสีนี้
  String pipelineId(int r, int g, int b) {
    final image = img.Image(width: 40, height: 40);
    img.fill(image, color: img.ColorRgb8(r, g, b));
    return classifier.classify(samplePatchAt(image, 0.5, 0.5)).reference.id;
  }

  group('ขนาดพื้นที่วัด', () {
    test('2.5% ของด้านสั้น เป็นเลขคี่ อย่างน้อย 3', () {
      expect(liveSampleSide(1920, 1080), 27);
      expect(liveSampleSide(1280, 720), 19);
      expect(liveSampleSide(640, 480), 13);
      expect(liveSampleSide(40, 30), 3);
      for (final (w, h) in [(1920, 1080), (1600, 1200), (100, 80)]) {
        expect(liveSampleSide(w, h).isOdd, isTrue);
      }
    });
  });

  group('YUV → RGB', () {
    test('สีเทา (U = V = 128) ได้ R = G = B = Y', () {
      for (final y in [0, 16, 128, 235, 255]) {
        expect(yuvToRgb(y, 128, 128), (y, y, y));
      }
    });

    test('แปลงไป-กลับคลาดไม่เกิน 2 ต่อช่อง', () {
      for (final (r, g, b) in [
        (204, 51, 51),
        (51, 102, 204),
        (51, 204, 102),
        (255, 255, 0),
        (128, 0, 128),
      ]) {
        final (y, u, v) = rgbToYuv(r, g, b);
        final (r2, g2, b2) = yuvToRgb(y, u, v);
        expect((r2 - r).abs(), lessThanOrEqualTo(2));
        expect((g2 - g).abs(), lessThanOrEqualTo(2));
        expect((b2 - b).abs(), lessThanOrEqualTo(2));
      }
    });
  });

  group('สีเดียวทั้งเฟรม: ชื่อสีตรงกับหน้าผลวิเคราะห์', () {
    final formats = <String, LiveFrame Function(RgbAt)>{
      'BGRA8888 (iOS)': (c) => bgraFrame(64, 48, c),
      'YUV420 U/V สลับ (Android)': (c) => yuvFrame(64, 48, c),
      'YUV420 3 plane แยก': (c) => yuvFrame(64, 48, c, interleaved: false),
      'NV21': (c) => nv21Frame(64, 48, c),
      'YUV420 หมุน 90°': (c) => yuvFrame(48, 64, c, rotation: 90),
    };
    // สีอ้างอิงทุกสี (ΔE ≈ 0) และสีทดสอบของหน้ากล้อง
    final colors = [
      for (final ref in classifier.references)
        (ref.rgb.r, ref.rgb.g, ref.rgb.b),
      (0xCC, 0x33, 0x33),
      (0x33, 0x66, 0xCC),
      (0x33, 0xCC, 0x66),
    ];

    for (final MapEntry(key: name, value: make) in formats.entries) {
      test(name, () {
        for (final (r, g, b) in colors) {
          final sample = sampleLiveFrame(make(solid(r, g, b)))!;
          final tolerance = name.startsWith('BGRA') ? 0 : 2;
          expect((sample.r - r).abs(), lessThanOrEqualTo(tolerance));
          expect((sample.g - g).abs(), lessThanOrEqualTo(tolerance));
          expect((sample.b - b).abs(), lessThanOrEqualTo(tolerance));
          expect(
            classifier.classify(sample).reference.id,
            pipelineId(r, g, b),
            reason: 'RGB($r, $g, $b) ใน $name',
          );
        }
      });
    }
  });

  group('จุดเล็งและทิศทางของเซนเซอร์', () {
    // กลางภาพสีแดง 9x9 รอบนอกเป็นสีน้ำเงิน
    (int, int, int) centerRed(int w, int h, int x, int y) =>
        (x - w ~/ 2).abs() <= 4 && (y - h ~/ 2).abs() <= 4
        ? (204, 51, 51)
        : (51, 102, 204);

    test('กลางจอวัดเฉพาะพื้นที่เล็กรอบจุดเล็ง ทุกองศาการหมุน', () {
      for (final rotation in [0, 90, 180, 270]) {
        final frame = yuvFrame(
          161,
          121,
          (x, y) => centerRed(161, 121, x, y),
          rotation: rotation,
        );
        final s = sampleLiveFrame(frame)!;
        expect(s.r, greaterThan(190), reason: 'rotation $rotation');
        expect(s.b, lessThan(70), reason: 'rotation $rotation');
      }
    });

    test('uprightToSensor ย้อนการหมุนตามเข็มนาฬิกาได้ถูกต้อง', () {
      expect(uprightToSensor(0.5, 0.5, 90), (0.5, 0.5));
      // จุดบนซ้ายของภาพตั้งตรง = มุมล่างซ้ายของภาพเซนเซอร์เมื่อหมุน 90°
      expect(uprightToSensor(0, 0, 90), (0.0, 1.0));
      expect(uprightToSensor(0, 0, 180), (1.0, 1.0));
      expect(uprightToSensor(0, 0, 270), (1.0, 0.0));
      expect(uprightToSensor(0.2, 0.7, 0), (0.2, 0.7));
    });

    test('จุดเล็งนอกกลางจอบนเฟรมที่ต้องหมุน 90°', () {
      // ภาพเซนเซอร์: ครึ่งล่าง (y มาก) แดง ครึ่งบนน้ำเงิน
      // หมุน 90° ตามเข็ม → ครึ่งล่างของเซนเซอร์ไปอยู่ทางซ้ายของภาพตั้งตรง
      final frame = bgraFrame(
        80,
        60,
        (x, y) => y >= 30 ? (204, 51, 51) : (51, 102, 204),
        rotation: 90,
      );
      final left = sampleLiveFrame(frame, fx: 0.25, fy: 0.5)!;
      final right = sampleLiveFrame(frame, fx: 0.75, fy: 0.5)!;
      expect(left, const RgbSample(204, 51, 51));
      expect(right, const RgbSample(51, 102, 204));
    });

    test('ตัดพิกเซลสุดขั้ว: จุดสะท้อนแสงเล็ก ๆ ไม่ทำให้สีเพี้ยน', () {
      final frame = bgraFrame(
        400,
        400,
        (x, y) => x == 200 && y == 200 ? (255, 255, 255) : (204, 51, 51),
      );
      expect(sampleLiveFrame(frame), const RgbSample(204, 51, 51));
    });
  });

  group('เฟรมผิดรูป', () {
    test('บัฟเฟอร์สั้นกว่าที่ stride บอก: คืน null ไม่ crash', () {
      final frame = LiveFrame(
        width: 100,
        height: 100,
        format: LiveFrameFormat.bgra8888,
        planes: [LivePlane(bytes: Uint8List(10), bytesPerRow: 400)],
      );
      expect(sampleLiveFrame(frame), isNull);
    });

    test('ไม่มี plane หรือขนาด 0: คืน null', () {
      expect(
        sampleLiveFrame(
          const LiveFrame(
            width: 0,
            height: 0,
            format: LiveFrameFormat.yuv420,
            planes: [],
          ),
        ),
        isNull,
      );
    });
  });
}
