// Test case จาก PLAN.md หัวข้อ 7 ที่ยังไม่มี test ครอบคลุม
import 'dart:io';
import 'dart:typed_data';

import 'package:colorsense_ai/core/accessibility/coloradd_symbol.dart';
import 'package:colorsense_ai/core/accessibility/color_name_label.dart';
import 'package:colorsense_ai/core/api/online_ai_client.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/photo_sample_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'helpers.dart';

/// ภาพตัวอย่าง "กระดาษสีแดง" ใน assets (ใช้ร่วมกับ integration test)
Uint8List redPaperPng() =>
    File('assets/samples/red_paper.png').readAsBytesSync();

/// ภาพแนวนอน 160x90: มุมขวาบนเป็นสีเขียว ส่วนอื่นเป็นสีน้ำเงิน
Uint8List landscapePng() {
  final image = img.Image(width: 160, height: 90);
  img.fill(image, color: img.ColorRgb8(0x33, 0x66, 0xCC));
  img.fillRect(
    image,
    x1: 120,
    y1: 0,
    x2: 159,
    y2: 22,
    color: img.ColorRgb8(0x33, 0xCC, 0x66),
  );
  return img.encodePng(image);
}

void main() {
  testWidgets(
    'Functional: กระดาษสีแดงล้วน → ตระกูลแดง + HEX + RGB + ColorADD',
    (tester) async {
      await openCapture(tester, galleryImage: redPaperPng);
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      final label = tester.widget<ColorNameLabel>(
        find.byKey(const Key('colorNameLabel')),
      );
      expect(label.reference.family, 'red');
      expect(textOf(tester, 'hexText'), matches(RegExp(r'^HEX #[0-9A-F]{6}$')));
      expect(rgbText(tester), matches(RegExp(r'^RGB \d+, \d+, \d+$')));
      final rgb = RegExp(r'\d+')
          .allMatches(rgbText(tester))
          .map((m) => int.parse(m[0]!))
          .toList();
      expect(rgb[0], greaterThan(190));
      expect(rgb[1], lessThan(50));
      expect(
        find.descendant(
          of: find.byKey(const Key('colorNameLabel')),
          matching: find.byType(ColorAddSymbol),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Camera: ภาพแนวนอนจากแกลเลอรี แตะมุมขวาบน ได้สีของมุมขวาบน', (
    tester,
  ) async {
    await openCapture(tester, galleryImage: landscapePng);
    await tester.tap(find.byKey(const Key('galleryButton')));
    await tester.pumpAndSettle();
    expect(rgbText(tester), 'RGB 51, 102, 204', reason: 'จุดกลางเป็นน้ำเงิน');
    final area = tester.getRect(find.byKey(const Key('photoTapArea')));
    final rect = containRect(
      area.size,
      const Size(160, 90),
    ).shift(area.topLeft);
    expect(rect.width, greaterThan(rect.height), reason: 'แสดงเป็นแนวนอน');
    await tester.tapAt(
      rect.topRight + Offset(-rect.width * 0.06, rect.height * 0.1),
    );
    await tester.pumpAndSettle();
    expect(rgbText(tester), 'RGB 51, 204, 102');
  });

  group(
    'Offline: โหมดอัตโนมัติ + ไม่มีเน็ต (โหมดเครื่องบิน) ทุกฟีเจอร์ยังได้ผล',
    () {
      for (final (path, resultKey) in [
        ('/analyze', 'hexText'),
        ('/fashion', 'garmentLabel'),
        ('/traffic', 'saveButton'),
        ('/food/banana', 'saveButton'),
      ]) {
        testWidgets(path, (tester) async {
          final client = FakeOnlineAiClient.succeed(sampleOnlineResult);
          await openCapture(
            tester,
            path: path,
            online: false,
            prefs: {
              'settings.aiMode': 'auto',
              'settings.onlineImageConsent': true,
            },
            extraOverrides: [
              onlineAiClientProvider.overrideWithValue(client),
              onlineAiConfigProvider.overrideWithValue(testOnlineConfig),
            ],
          );
          await tester.tap(find.byKey(const Key('galleryButton')));
          await tester.pumpAndSettle();
          await tester.dragUntilVisible(
            find.byKey(Key(resultKey)),
            find.byType(Scrollable).hitTestable().first,
            const Offset(0, -200),
          );
          expect(find.byKey(Key(resultKey)), findsOneWidget);
          expect(client.calls, isEmpty, reason: 'ไม่มีเน็ต ไม่ส่งภาพ');
          expect(tester.takeException(), isNull);
        });
      }
    },
  );

  testWidgets('Dark/Light × 5 โปรไฟล์: ค่าสีของผลวิเคราะห์ไม่เปลี่ยนตามธีม', (
    tester,
  ) async {
    final seen = <String>{};
    for (final profile in VisionProfile.values) {
      for (final mode in ['light', 'dark']) {
        await openCapture(
          tester,
          themeMode: mode,
          prefs: {'settings.visionProfile': profile.name},
        );
        await tester.tap(find.byKey(const Key('galleryButton')));
        await tester.pumpAndSettle();
        expect(find.byType(PhotoSampleView), findsOneWidget);
        seen.add('${textOf(tester, 'hexText')} | ${rgbText(tester)}');
        await tester.pumpWidget(const SizedBox());
      }
    }
    expect(seen, {'HEX #3366CC | RGB 51, 102, 204'});
  });
}
