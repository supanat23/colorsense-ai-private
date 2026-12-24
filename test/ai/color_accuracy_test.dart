import 'dart:io';
import 'dart:math' as math;

import 'package:colorsense_ai/core/ai/analysis_pipeline.dart';
import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/core/ai/offline/live_target.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../helpers.dart';
import '../live_frames.dart';

RgbSample _hex(String h) {
  final v = int.parse(h.replaceFirst('#', ''), radix: 16);
  return RgbSample((v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF);
}

void main() {
  final classifier = loadTestClassifier();

  group('ความแม่นของชื่อสี', () {
    test('ผลสำรวจชื่อสี: สัญลักษณ์ ColorSym ถูกอย่างน้อย 92% ทั้งสองชุด', () {
      final hits = <String, int>{}, totals = <String, int>{};
      for (final line in File(
        'test/fixtures/color_survey.tsv',
      ).readAsLinesSync()) {
        if (line.startsWith('# ') || line.isEmpty) continue;
        final [hex, code, set] = line.split('\t');
        totals[set] = (totals[set] ?? 0) + 1;
        if (classifier.classify(_hex(hex)).reference.colorSymCode == code) {
          hits[set] = (hits[set] ?? 0) + 1;
        }
      }
      expect(totals, {'tune': 260, 'holdout': 252});
      for (final set in totals.keys) {
        final accuracy = hits[set]! / totals[set]!;
        printOnFailure('$set: ${(accuracy * 100).toStringAsFixed(1)}%');
        expect(accuracy, greaterThanOrEqualTo(0.92), reason: set);
      }
    });

    // สีที่เคยเรียกผิด (ชื่อเดิมอยู่ในคอมเมนต์)
    const fixed = {
      '#008080': 'teal', // เทา
      '#0B8B87': 'teal', // เทา
      '#00FFFF': 'turquoise', // เขียวมิ้นต์
      '#02D8E9': 'turquoise', // เขียวมิ้นต์
      '#000080': 'navy', // ม่วงเข้ม
      '#00035B': 'navy', // ม่วงเข้ม
      '#FFA500': 'orange', // เหลืองมัสตาร์ด
      '#D5FFFF': 'light_blue', // เขียวมิ้นต์
      '#FF0000': 'red', // ต้องไม่กลายเป็นแดงอมส้ม
      '#FF00FF': 'magenta',
      '#FF6347': 'orange_red',
      '#B22222': 'brick_red',
      '#3F5877': 'denim',
      '#5A4FCF': 'violet_blue',
      '#7FFF00': 'vivid_green',
    };
    fixed.forEach((hex, id) {
      test('$hex คือ $id', () {
        expect(classifier.classify(_hex(hex)).reference.id, id);
      });
    });

    test('เฉดเพิ่มเติมได้ชื่อเดียวกับสีหลัก และไม่เปลี่ยนค่าที่วัดได้', () {
      final m = classifier.classify(const RgbSample(0, 0, 255));
      expect(m.reference.id, 'blue');
      expect(m.level, ConfidenceLevel.high);
      expect(m.hex, '#0000FF');
    });
  });

  group('วัดสีจากภาพถ่าย', () {
    const red = (0xC8, 0x28, 0x28), white = (0xF0, 0xF0, 0xF0);
    img.Image paint(int size, (int, int, int) Function(int x, int y) at) {
      final image = img.Image(width: size, height: size);
      for (final p in image) {
        final (r, g, b) = at(p.x, p.y);
        p.setRgb(r, g, b);
      }
      return image;
    }

    test('แตะใกล้ขอบวัตถุ: ไม่ผสมสีกับพื้นหลัง', () {
      final image = paint(200, (x, y) => x <= 102 ? red : white);
      expect(sampleDominantAt(image, 0.5, 0.5), _hex('#C82828'));
      // วิธีเดิมเฉลี่ยข้ามขอบ ได้สีชมพูที่ไม่มีอยู่จริงในภาพ
      expect(samplePatchAt(image, 0.5, 0.5).g, greaterThan(0x50));
    });

    test('วัตถุเล็กที่กินไม่ถึงครึ่งพื้นที่วัด ยังได้สีของจุดที่แตะ', () {
      // รัศมีวัด 7: วงกลมรัศมี 4.5 ≈ 40% ของพื้นที่
      final image = paint(
        201,
        (x, y) =>
            math.pow(x - 100, 2) + math.pow(y - 100, 2) <= 20 ? red : white,
      );
      expect(sampleDominantAt(image, 0.5, 0.5), _hex('#C82828'));
    });

    test('ภาพความละเอียดสูง: แตะโดนจุดด่างเล็ก ๆ ยังได้สีของผ้า', () {
      final image = paint(
        3000,
        (x, y) => (x - 1500).abs() <= 6 && (y - 1500).abs() <= 6 ? white : red,
      );
      expect(photoSampleRadius(3000, 4000), 18);
      final r = AnalysisPipeline(classifier).analyze(image, 0.5, 0.5);
      expect(r.hex, '#C82828');
    });

    test('แตะมุมภาพได้ และไม่แก้ไขภาพต้นฉบับ', () {
      final image = paint(40, (x, y) => (x * 6, y * 6, 90));
      final before = image.getBytes().toList();
      for (final (x, y) in [(0.0, 0.0), (1.0, 1.0), (0.0, 1.0)]) {
        sampleDominantAt(image, x, y);
      }
      expect(image.getBytes().toList(), before);
    });
  });

  test('ภาพสด: วัตถุตรงกากบาทกินราว 40% ของกรอบ ชนะพื้นหลังสีเดียว', () {
    final frame = bgraFrame(
      201,
      201,
      (x, y) => (x - 100).abs() <= 6 && (y - 100).abs() <= 6
          ? (0xC8, 0x28, 0x28)
          : (0xE6, 0xE6, 0xE6),
    );
    final s = LiveBoxSampler().sample(frame, fraction: 21 / 201)!;
    expect(s.rgb, _hex('#C82828'));
    expect(s.consistency, closeTo(169 / 441, 1e-9));
  });
}
