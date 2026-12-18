import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/orb/voice_command_router.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:colorsense_ai/features/traffic/application/curb_marking_analyzer.dart';
import 'package:colorsense_ai/features/traffic/application/hsv.dart';
import 'package:colorsense_ai/features/traffic/application/traffic_signal_classifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// โคมไฟสังเคราะห์: ตัวโคมมืด ดวงไฟกลม (มีแกนสว่างเกือบขาวแบบ LED) ที่ ([cx], [cy])
img.Image lamp(
  int r,
  int g,
  int b, {
  double cx = 0.5,
  double cy = 0.5,
  double radius = 14,
  int width = 200,
  int height = 300,
}) {
  final image = img.Image(width: width, height: height)
    ..clear(img.ColorRgb8(28, 30, 32));
  final x0 = cx * width, y0 = cy * height;
  for (final p in image) {
    final dx = p.x - x0, dy = p.y - y0;
    final d2 = dx * dx + dy * dy;
    if (d2 <= 9) {
      p.setRgb(255, 255, 235);
    } else if (d2 <= radius * radius) {
      p.setRgb(r, g, b);
    }
  }
  return image;
}

/// แถบสีแนวตั้งสลับกันตามลำดับ [colors]
img.Image stripes(
  List<List<int>> colors, {
  int width = 240,
  int height = 160,
  int band = 12,
}) {
  final image = img.Image(width: width, height: height);
  for (final p in image) {
    final c = colors[(p.x ~/ band) % colors.length];
    p.setRgb(c[0], c[1], c[2]);
  }
  return image;
}

const red = [211, 47, 47];
const white = [245, 245, 245];
const yellow = [255, 210, 0];
const black = [22, 22, 22];

void main() {
  const classifier = TrafficSignalClassifier();
  const curb = CurbMarkingAnalyzer();

  group('TrafficSignalClassifier: ภาพสังเคราะห์', () {
    test('ไฟแดง', () {
      final r = classifier.classify(lamp(230, 30, 40));
      expect(r.signal, TrafficSignal.red);
      expect(r.confidence, greaterThan(0.9));
    });

    test('ไฟเหลือง (อำพัน)', () {
      final r = classifier.classify(lamp(255, 176, 0));
      expect(r.signal, TrafficSignal.yellow);
      expect(r.confidence, greaterThan(0.9));
    });

    test('ไฟเขียว (เขียวอมฟ้าแบบ LED)', () {
      final r = classifier.classify(lamp(0, 220, 150));
      expect(r.signal, TrafficSignal.green);
      expect(r.confidence, greaterThan(0.9));
    });

    test('ภาพมืด: unknown ความมั่นใจ 0', () {
      final dark = img.Image(width: 200, height: 300)
        ..clear(img.ColorRgb8(18, 18, 20));
      final r = classifier.classify(dark);
      expect(r.signal, TrafficSignal.unknown);
      expect(r.confidence, 0);
    });

    test('ดวงไฟมืด (ไม่ได้ติด): unknown', () {
      expect(
        classifier.classify(lamp(90, 12, 12)).signal,
        TrafficSignal.unknown,
      );
    });

    test('ไฟดวงเล็กมาก (ไม่ได้เล็ง): unknown', () {
      expect(
        classifier.classify(lamp(230, 30, 40, radius: 4)).signal,
        TrafficSignal.unknown,
      );
    });

    test('สีก้ำกึ่งระหว่างแดงกับเหลือง (ส้ม): unknown ไม่เดา', () {
      expect(
        classifier.classify(lamp(255, 85, 0)).signal,
        TrafficSignal.unknown,
      );
    });

    test('แสงขาว/ไม่อิ่มตัว: unknown', () {
      expect(
        classifier.classify(lamp(240, 235, 225)).signal,
        TrafficSignal.unknown,
      );
    });

    test('แดงกับเขียวปนกันในกรอบ: unknown', () {
      final image = img.Image(width: 200, height: 300)
        ..clear(img.ColorRgb8(28, 30, 32));
      for (final p in image) {
        if (p.y > 130 && p.y < 170 && p.x > 80 && p.x < 120) {
          p.x < 100 ? p.setRgb(230, 30, 40) : p.setRgb(0, 220, 150);
        }
      }
      final r = classifier.classify(image);
      expect(r.signal, TrafficSignal.unknown);
      expect(r.confidence, lessThan(TrafficSignalClassifier.minConfidence));
    });

    test('อ่านเฉพาะในกรอบเล็ง: ย้ายกรอบไปที่ดวงไฟจึงได้ผล', () {
      final image = lamp(0, 220, 150, cx: 0.3, cy: 0.2);
      expect(classifier.classify(image).signal, TrafficSignal.unknown);
      expect(
        classifier.classify(image, cx: 0.3, cy: 0.2).signal,
        TrafficSignal.green,
      );
    });

    test('ไม่แก้ไขภาพต้นฉบับ', () {
      final image = lamp(230, 30, 40);
      final before = image.getBytes().toList();
      classifier.classify(image);
      curb.analyze(image);
      expect(image.getBytes().toList(), before);
    });

    test('ช่วง hue', () {
      expect(TrafficSignalClassifier.hueClass(0), TrafficSignal.red);
      expect(TrafficSignalClassifier.hueClass(350), TrafficSignal.red);
      expect(TrafficSignalClassifier.hueClass(20), isNull);
      expect(TrafficSignalClassifier.hueClass(45), TrafficSignal.yellow);
      expect(TrafficSignalClassifier.hueClass(80), isNull);
      expect(TrafficSignalClassifier.hueClass(160), TrafficSignal.green);
      expect(TrafficSignalClassifier.hueClass(230), isNull);
    });

    test('Hsv.fromRgb', () {
      final h = Hsv.fromRgb(255, 0, 0);
      expect((h.h, h.s, h.v), (0.0, 1.0, 1.0));
      expect(Hsv.fromRgb(0, 255, 0).h, 120);
      expect(Hsv.fromRgb(0, 0, 255).h, 240);
      expect(Hsv.fromRgb(128, 128, 128).s, 0);
    });
  });

  group('CurbMarkingAnalyzer', () {
    test('ขาวแดง', () {
      final r = curb.analyze(stripes([red, white]));
      expect(r.marking, CurbMarking.redWhite);
      expect(r.colors, [CurbColor.red, CurbColor.white]);
      expect(r.confidence, greaterThan(0.9));
    });

    test('ขาวเหลือง', () {
      expect(
        curb.analyze(stripes([yellow, white])).marking,
        CurbMarking.yellowWhite,
      );
    });

    test('ขาวดำ', () {
      expect(
        curb.analyze(stripes([black, white])).marking,
        CurbMarking.blackWhite,
      );
    });

    test('เหลืองล้วน', () {
      expect(curb.analyze(stripes([yellow])).marking, CurbMarking.yellow);
    });

    test('พื้นถนนสีเทา: unknown', () {
      expect(
        curb
            .analyze(
              stripes([
                [120, 120, 118],
              ]),
            )
            .marking,
        CurbMarking.unknown,
      );
    });

    test('แดง เหลือง ขาว ปนกัน (ก้ำกึ่ง): unknown ไม่เดา', () {
      expect(
        curb.analyze(stripes([red, white, yellow, white])).marking,
        CurbMarking.unknown,
      );
    });

    test('แดงล้วนไม่มีขาว: unknown', () {
      expect(curb.analyze(stripes([red])).marking, CurbMarking.unknown);
    });
  });

  test('คำสั่ง Orb "สัญญาณไฟ" / "traffic light" ไปหน้า /traffic', () {
    final matcher = VoiceCommandMatcher(
      FeatureRegistry(featureModules).orbCommands,
    );
    expect(matcher.match('ดูสัญญาณไฟ')?.command.location, '/traffic');
    expect(matcher.match('traffic light')?.command.location, '/traffic');
  });
}
