// ธีมทดลองไล่สีเข้ม: token, คอนทราสต์, สวิตช์ในตั้งค่า, การจำค่า,
// การใช้ในหน้าหลัก, textScale 200% และการลดการเคลื่อนไหว
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/contrast.dart';
import 'package:colorsense_ai/core/theme/style_tokens.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/theme_repository.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/settings/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'helpers.dart';
import 'settings_test.dart' show openSettings, tapKey, scrollTo;
import 'theme/contrast_test.dart' show failingPairs;
import 'theme_matrix_test.dart' show scrollThrough, usePhone;

/// จุดของสีไล่ทั้งเส้น (stop + จุดระหว่างทาง) แบบเดียวกับ Color.lerp
List<Color> gradientPoints(List<Color> stops, {int samples = 20}) => [
  for (var i = 0; i < stops.length - 1; i++)
    for (var j = 0; j < samples; j++)
      Color.lerp(stops[i], stops[i + 1], j / samples)!,
  stops.last,
];

double worstContrast(Color fg, List<Color> stops) =>
    gradientPoints(stops)
        .map((c) => contrastRatioOf(fg, c))
        .reduce((a, b) => a < b ? a : b);

ColorTokens tokensAt(WidgetTester tester, Finder f) => tester.element(f).tokens;
StyleTokens styleAt(WidgetTester tester, Finder f) =>
    tester.element(f).appStyle;

void setTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  final repo = loadTestThemes();
  final palette = repo.gradientPalette!;
  final base = repo.gradientTokens!;

  group('token ของธีมทดลอง', () {
    test('ชุดสีมีธีมทดลอง และไม่นับรวมใน 10 ธีมของ Vision Profile', () {
      expect(repo.hasGradientTheme, isTrue);
      expect(repo.themeIds, isNot(contains(ThemeRepository.gradientThemeId)));
      expect(repo.themeIds, hasLength(10));
      expect(colorToHex(base.background), '#15151B');
      expect(colorToHex(base.surface), '#22222B');
      expect(palette.accent.map(colorToHex), ['#3D5AFE', '#8B5CF6', '#D946EF']);
    });

    test(
      'ทุก Vision Profile: 26 คู่สีผ่านเกณฑ์ และสีสถานะมาจากธีมมืดของโปรไฟล์',
      () {
        final fails = <String>[];
        for (final p in VisionProfile.values) {
          final t = repo.gradientTokensFor(p);
          fails.addAll(failingPairs('gradient[${p.name}]', t.toHexMap()));
          final dark = repo.tokensFor(p, Brightness.dark);
          expect(t.success, dark.success);
          expect(t.warning, dark.warning);
          expect(t.error, dark.error);
          for (final status in [t.success, t.warning, t.error]) {
            expect(
              contrastRatioOf(status, t.surfaceVariant),
              greaterThanOrEqualTo(4.5),
            );
          }
        }
        expect(fails, isEmpty, reason: fails.join('\n'));
      },
    );

    test('ข้อความบนปุ่มไล่สีผ่าน 4.5:1 ทุกจุดของ gradient', () {
      expect(
        worstContrast(palette.onGradient, palette.button),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatioOf(base.buttonText, base.button),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('ข้อความรองไม่ซีด (≥ 4.5:1 บนพื้น การ์ด และ surfaceVariant)', () {
      for (final bg in [base.background, base.surface, base.surfaceVariant]) {
        expect(
          contrastRatioOf(base.textSecondary, bg),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('ปุ่ม/กราฟิก/ขอบไล่สีผ่าน 3:1 กับพื้นหลังและการ์ดทุกจุด', () {
      for (final bg in [base.background, base.surface]) {
        expect(worstContrast(bg, palette.button), greaterThanOrEqualTo(3));
        expect(worstContrast(bg, palette.accent), greaterThanOrEqualTo(3));
        expect(contrastRatioOf(base.border, bg), greaterThanOrEqualTo(3));
      }
      // ไอคอนสีพื้นบน CS Orb ไล่สี และปุ่มสวิตช์บนแถบที่เปิด
      expect(
        worstContrast(base.background, palette.accent),
        greaterThanOrEqualTo(3),
      );
      expect(
        contrastRatioOf(palette.onGradient, base.accent),
        greaterThanOrEqualTo(3),
      );
    });

    test(
      'ธีมเดิมไม่เปลี่ยน: ไม่มีสีไล่ ปุ่มไม่มี backgroundBuilder มุมการ์ด 12',
      () {
        final theme = buildAppTheme(repo.byId('normal_light'));
        final style = theme.extension<StyleTokens>()!;
        expect(style.isGradient, isFalse);
        expect(style.buttonGradient, isNull);
        expect(theme.filledButtonTheme.style!.backgroundBuilder, isNull);
        final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(12));
      },
    );

    test('ธีมทดลอง: ปุ่มหลักไล่สี การ์ดมุมโค้ง 22 และโหมดมืด', () {
      final theme = buildAppTheme(
        repo.gradientTokensFor(VisionProfile.normal),
        style: StyleTokens.gradient(palette),
      );
      expect(theme.brightness, Brightness.dark);
      expect(theme.filledButtonTheme.style!.backgroundBuilder, isNotNull);
      expect(theme.segmentedButtonTheme.style!.backgroundBuilder, isNotNull);
      final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(22));
      expect(theme.extension<ColorTokens>()!.background, base.background);
    });
  });

  group('สวิตช์ธีมทดลองในตั้งค่า', () {
    setUpAll(loadAppFonts);

    testWidgets(
      'สลับเปิด/ปิด มีผลทันที มีป้ายข้อความ และจำค่าหลังเปิดแอปใหม่',
      (tester) async {
        final h = await openSettings(tester);
        final page = find.byType(SettingsPage);
        expect(
          tokensAt(tester, page),
          repo.tokensFor(VisionProfile.normal, Brightness.light),
        );
        expect(styleAt(tester, page).isGradient, isFalse);

        final tile = find.byKey(const Key('gradientThemeSwitch'));
        await scrollTo(tester, find.byKey(const Key('gradientThemeSwitch')));
        // ป้ายสถานะเป็นข้อความ (ไม่ใช้สีอย่างเดียว)
        expect(
          find.descendant(of: tile.first, matching: find.text('ปิด')),
          findsOneWidget,
        );

        await tapKey(tester, 'gradientThemeSwitch');
        expect(h.c.read(gradientThemeProvider), isTrue);
        expect(styleAt(tester, page).isGradient, isTrue);
        expect(tokensAt(tester, page).background, base.background);
        expect(
          Theme.of(tester.element(page)).brightness,
          Brightness.dark,
          reason: 'ธีมทดลองใช้โหมดมืดแม้ตั้งโหมดสว่างไว้',
        );
        expect(
          find.descendant(of: tile.first, matching: find.text('เปิด')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('gradientThemeNote')), findsOneWidget);
        expect(tester.takeException(), isNull);

        // เปิดแอปใหม่: ค่ายังอยู่
        final reopened = (await makeSettingsStore(reset: false)).load();
        expect(reopened.gradientTheme, isTrue);
        final c2 = await makeContainer(resetPrefs: false);
        addTearDown(c2.dispose);
        expect(c2.read(gradientThemeProvider), isTrue);
        expect(c2.read(styleTokensProvider).isGradient, isTrue);

        // ปิดแล้วกลับธีมเดิม
        await tapKey(tester, 'gradientThemeSwitch');
        expect(h.c.read(gradientThemeProvider), isFalse);
        expect(styleAt(tester, page).isGradient, isFalse);
        expect(
          tokensAt(tester, page),
          repo.tokensFor(VisionProfile.normal, Brightness.light),
        );
        expect(find.byKey(const Key('gradientThemeNote')), findsNothing);
        expect(
          (await makeSettingsStore(reset: false)).load().gradientTheme,
          isFalse,
        );
      },
    );

    testWidgets('ลดการเคลื่อนไหว: สลับธีมทันทีโดยไม่ค่อย ๆ เปลี่ยนสี', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final h = await openSettings(tester);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeAnimationDuration, Duration.zero);

      await h.c.read(gradientThemeProvider.notifier).set(true);
      await tester.pump(); // เฟรมเดียว
      await tester.pump();
      final page = find.byType(SettingsPage);
      expect(tokensAt(tester, page).background, base.background);
    });

    testWidgets('ปกติ: เปลี่ยนธีมแบบนุ่มนวลตามค่าเริ่มต้นของ MaterialApp', (
      tester,
    ) async {
      await openSettings(tester);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeAnimationDuration, kThemeAnimationDuration);
    });
  });

  group('ธีมทดลองในหน้าหลัก ที่ textScale 200%', () {
    setUpAll(loadAppFonts);
    const prefs = <String, Object>{
      'settings.gradientTheme': true,
      'settings.language': 'th',
    };

    for (final profile in [VisionProfile.normal, VisionProfile.deuteranopia]) {
      testWidgets('Dashboard ใช้ธีมทดลองและไม่ overflow (${profile.name})', (
        tester,
      ) async {
        usePhone(tester);
        setTextScale(tester, 2.0);
        final c = await makeContainer(
          prefs: {...prefs, 'settings.visionProfile': profile.name},
        );
        addTearDown(c.dispose);
        await tester.pumpWidget(buildApp(c));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final list = find.byKey(const Key('dashboardList'));
        expect(styleAt(tester, list).isGradient, isTrue);
        expect(tokensAt(tester, list), repo.gradientTokensFor(profile));
        expect(MediaQuery.textScalerOf(tester.element(list)).scale(10), 20);
        await scrollThrough(tester, find.byType(Scrollable).first);
      });
    }

    testWidgets('Settings ใช้ธีมทดลองและไม่ overflow', (tester) async {
      usePhone(tester);
      setTextScale(tester, 2.0);
      final c = await makeContainer(prefs: prefs);
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/settings');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(styleAt(tester, find.byType(SettingsPage)).isGradient, isTrue);
      await scrollThrough(tester, find.byType(Scrollable).hitTestable().first);
    });

    testWidgets('หน้าผลวิเคราะห์ใช้ธีมทดลองและไม่ overflow', (tester) async {
      setTextScale(tester, 2.0);
      final h = await openCapture(
        tester,
        language: 'th',
        prefs: const {'settings.gradientTheme': true},
      );
      expect(h, isNotNull);
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      final hex = find.byKey(const Key('hexText'));
      expect(hex, findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(styleAt(tester, hex).isGradient, isTrue);
      await scrollThrough(tester, find.byType(Scrollable).hitTestable().first);
    });
  });

  test('settingsStore ค่าเริ่มต้นของธีมทดลองคือปิด', () async {
    final store = await makeSettingsStore();
    expect(store.load().gradientTheme, isFalse);
  });
}
