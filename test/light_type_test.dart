import 'dart:math' as math;

import 'package:colorsense_ai/core/ai/offline/light_correction.dart';
import 'package:colorsense_ai/core/ai/offline/pixel_sampler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'helpers.dart';
import 'live_frames.dart';

RgbSample _hex(String h) {
  final v = int.parse(h.substring(1), radix: 16);
  return RgbSample(v >> 16, (v >> 8) & 0xFF, v & 0xFF);
}

/// กระดาษขาวและเสื้อเทาใต้หลอดส้ม หลังกล้องแก้สีไปแล้วบางส่วน
const warmWhite = RgbSample(255, 226, 188);
const warmGrey = RgbSample(148, 128, 106);

void main() {
  final classifier = loadTestClassifier();
  String idOf(RgbSample c, [LightType light = LightType.normal]) =>
      classifier.classify(c, light: light.correction).reference.id;

  group('สีที่เกือบดำ', () {
    const tinted = {
      '#0A1F10': 'very_dark_green',
      '#0F2414': 'very_dark_green',
      '#1A2A1A': 'very_dark_green',
      '#2A0808': 'very_dark_red',
      '#1E0A2A': 'very_dark_purple',
      '#0A0F24': 'navy',
      '#1E120A': 'dark_brown',
    };
    tinted.forEach((hex, id) {
      test('$hex คือ $id ไม่ใช่ดำ', () => expect(idOf(_hex(hex)), id));
    });

    test('ของดำจริงยังเป็นดำหรือเทา แม้แสงและ noise ทำให้ติดสีจาง ๆ', () {
      final random = math.Random(7);
      for (var i = 0; i < 2000; i++) {
        final base = 12 + random.nextInt(24);
        final light = 0.7 + random.nextDouble() * 0.5;
        int channel() => linearToSrgb(
          srgbToLinear(base) * light * (0.88 + random.nextDouble() * 0.24),
        );
        final c = RgbSample(channel(), channel(), channel());
        expect(
          classifier.classify(c).family,
          anyOf('black', 'grey'),
          reason: '$c',
        );
      }
    });

    for (final light in LightType.values) {
      test('ดำสนิทเป็นดำทุกชนิดแสง (${light.name})', () {
        for (final v in [0, 8, 16, 20]) {
          expect(idOf(RgbSample(v, v, v), light), 'black', reason: '$v');
        }
      });
    }
  });

  group('ชนิดแสง', () {
    test('หลอดส้ม: ของสีขาวและเทากลับมาเป็นสีกลาง', () {
      for (final c in [warmWhite, warmGrey]) {
        expect(classifier.classify(c).family, isNot(anyOf('grey', 'white')));
        expect(
          classifier.classify(c, light: LightType.warmBulb).family,
          anyOf('grey', 'white', 'silver'),
        );
      }
    });

    test('ค่าที่วัดได้ไม่เปลี่ยนทุกชนิดแสง และ "ปกติ" ไม่ชดเชย', () {
      final plain = classifier.classify(warmGrey);
      for (final light in LightType.values) {
        final m = classifier.classify(warmGrey, light: light.correction);
        expect(m.hex, plain.hex);
        expect(m.lab.toList(), plain.lab.toList());
        expect(m.lightAdjusted, light != LightType.normal);
      }
      expect(LightType.normal.apply(warmGrey), warmGrey);
    });

    test('ขาวโพลนไม่กลายเป็นฟ้า', () {
      for (final light in LightType.values) {
        expect(idOf(const RgbSample(255, 255, 255), light), 'white');
      }
    });

    test('ฐาน 1000 ลักซ์: แสงน้อยกว่าฐานสว่างขึ้น แสงมากกว่าไม่มืดลงมาก', () {
      expect(baseLux, 1000);
      const grey = RgbSample(100, 100, 100);
      double luma(RgbSample c) => 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;
      expect(luma(LightType.warmBulb.apply(grey)), greaterThan(103));
      expect(luma(LightType.whiteBulb.apply(grey)), greaterThan(101));
      expect(luma(LightType.sun.apply(grey)), closeTo(100, 2));
      expect(luma(LightType.shade.apply(grey)), closeTo(100, 2));
    });
  });

  group('หน้าจอ', () {
    Future<void> emit(WidgetTester tester, Harness h) async {
      for (var i = 0; i < 6; i++) {
        h.cameras.last.emit(solidFrame(warmGrey.r, warmGrey.g, warmGrey.b));
      }
      await tester.pumpAndSettle();
    }

    String text(WidgetTester tester, String key) =>
        tester.widget<Text>(find.byKey(Key(key))).data!;

    testWidgets('ภาพสด: แตะปุ่มเลือกหลอดส้ม ชื่อสีเปลี่ยนโดยไม่ต้องกดถ่าย '
        'ตัวอย่างสีบนจอไม่เปลี่ยน และภาพถ่ายใช้แสงเดียวกัน', (tester) async {
      final h = await openCapture(tester);
      await emit(tester, h);
      final before = text(tester, 'liveColorName');
      Color swatch() =>
          (tester
                      .widget<Container>(
                        find.byKey(const Key('liveColorSwatch')),
                      )
                      .decoration!
                  as BoxDecoration)
              .color!;
      final shown = swatch();
      expect(find.text('Light: Normal'), findsOneWidget);

      await tester.tap(find.byKey(const Key('liveLightButton')));
      await tester.pumpAndSettle();
      for (final type in LightType.values) {
        expect(
          tester.getSize(find.byKey(Key('light_${type.name}'))).height,
          greaterThanOrEqualTo(64),
        );
      }
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.tap(find.byKey(const Key('light_warmBulb')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lightSheet')), findsNothing);
      expect(find.text('Light: Orange bulb'), findsOneWidget);

      await emit(tester, h);
      expect(text(tester, 'liveColorName'), isNot(before));
      expect(text(tester, 'liveColorName'), contains(RegExp('[Gg]rey')));
      expect(swatch(), shown);

      await tester.tap(find.byKey(const Key('shutterButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lightAdjustedNote')), findsOneWidget);
      expect(text(tester, 'hexText'), contains('#3366CC'));

      // เปลี่ยนกลับจากหน้าผลภาพถ่าย
      await tester.ensureVisible(find.byKey(const Key('photoLightButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photoLightButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('light_normal')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lightAdjustedNote')), findsNothing);
      expect(text(tester, 'hexText'), contains('#3366CC'));
    });

    testWidgets('จอเล็ก ตัวอักษรใหญ่: เลื่อนถึงทุกปุ่มและไม่ล้น', (
      tester,
    ) async {
      final h = await openCapture(tester, language: 'th', fontScale: 1.6);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      await emit(tester, h);
      await tester.tap(find.byKey(const Key('liveLightButton')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('light_whiteBulb')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('light_whiteBulb')));
      await tester.pumpAndSettle();
      expect(find.text('แสง: หลอดไฟสีขาว'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
