// ธีมทดลองไล่สี: token ตาม Vision Profile x สว่าง/มืด, คอนทราสต์, สวิตช์ในตั้งค่า,
// การจำค่า, การใช้ในหน้าหลัก, textScale 200% และการลดการเคลื่อนไหว
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/theme/app_theme.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/contrast.dart';
import 'package:colorsense_ai/core/theme/gradient_shapes.dart';
import 'package:colorsense_ai/core/theme/style_tokens.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/core/widgets/app_button.dart';
import 'package:colorsense_ai/core/widgets/app_progress_bar.dart';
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

/// ทุกคู่ (โปรไฟล์, ความสว่าง)
final allCombos = [
  for (final p in VisionProfile.values)
    for (final b in Brightness.values) (p, b),
];

String comboName((VisionProfile, Brightness) c) => '${c.$1.name}_${c.$2.name}';

double hueOf(Color c) => HSVColor.fromColor(c).hue;
bool isGray(Color c) => (c.r - c.g).abs() < 1e-6 && (c.g - c.b).abs() < 1e-6;

void main() {
  final repo = loadTestThemes();
  final base = repo.gradientTokensFor(VisionProfile.normal, Brightness.dark);
  final palette = repo.gradientPaletteFor(
    VisionProfile.normal,
    Brightness.dark,
  );

  group('token ของธีมทดลอง', () {
    test('มีธีมทดลองครบ 10 ชุด และไม่นับรวมใน 10 ธีมของ Vision Profile', () {
      expect(repo.hasGradientTheme, isTrue);
      expect(repo.gradientThemeIds, hasLength(10));
      expect(repo.themeIds.where((id) => id.startsWith('gradient_')), isEmpty);
      expect(repo.themeIds, hasLength(10));
      // normal โหมดมืด: ไล่สีน้ำเงิน-ม่วง-ชมพูแบบเดิม
      expect(colorToHex(base.background), '#15151B');
      expect(colorToHex(base.surface), '#22222B');
      expect(palette.accent.map(colorToHex), ['#536DFE', '#8B5CF6', '#D946EF']);
      expect(palette.button.map(colorToHex), ['#3D5AFE', '#7B4CF0', '#B23ACB']);
    });

    test(
      'ทุกโปรไฟล์ x สว่าง/มืด: 26 คู่สีผ่านเกณฑ์ และสีสถานะเท่ากับธีมเดิม',
      () {
        final fails = <String>[];
        for (final c in allCombos) {
          final (p, b) = c;
          final t = repo.gradientTokensFor(p, b);
          fails.addAll(failingPairs('gradient_${comboName(c)}', t.toHexMap()));
          final classic = repo.tokensFor(p, b);
          expect(t.success, classic.success, reason: comboName(c));
          expect(t.warning, classic.warning, reason: comboName(c));
          expect(t.error, classic.error, reason: comboName(c));
          for (final status in [t.success, t.warning, t.error]) {
            expect(
              contrastRatioOf(status, t.surfaceVariant),
              greaterThanOrEqualTo(4.5),
              reason: comboName(c),
            );
          }
        }
        expect(fails, isEmpty, reason: fails.join('\n'));
      },
    );

    test('ทุกโปรไฟล์ x สว่าง/มืด: คอนทราสต์ AA ของสีไล่ทุกจุด', () {
      for (final c in allCombos) {
        final (p, b) = c;
        final t = repo.gradientTokensFor(p, b);
        final g = repo.gradientPaletteFor(p, b);
        final why = comboName(c);
        // ข้อความบนปุ่ม/แท็บไล่สี และชิป/ป้ายค่าสไลเดอร์ (พื้น button)
        expect(
          worstContrast(g.onGradient, g.button),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        expect(
          contrastRatioOf(g.onGradient, t.button),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        expect(
          contrastRatioOf(t.buttonText, t.button),
          greaterThanOrEqualTo(4.5),
          reason: why,
        );
        for (final bg in [t.background, t.surface]) {
          expect(
            worstContrast(bg, g.button),
            greaterThanOrEqualTo(3),
            reason: why,
          );
          expect(
            worstContrast(bg, g.accent),
            greaterThanOrEqualTo(3),
            reason: why,
          );
        }
        // แถบสไลเดอร์/กราฟที่เลือก กับส่วนที่ยังไม่เลือก
        expect(
          worstContrast(t.surfaceVariant, g.accent),
          greaterThanOrEqualTo(3),
          reason: why,
        );
        // ไอคอนสีพื้นบน CS Orb และปุ่มหมุนบนแถบที่เปิด
        expect(
          worstContrast(t.background, g.accent),
          greaterThanOrEqualTo(3),
          reason: why,
        );
        expect(
          worstContrast(g.onGradient, g.accent),
          greaterThanOrEqualTo(3),
          reason: why,
        );
        expect(
          contrastRatioOf(g.onGradient, t.accent),
          greaterThanOrEqualTo(3),
          reason: why,
        );
        for (final bg in [t.background, t.surface, t.surfaceVariant]) {
          expect(
            contrastRatioOf(t.textSecondary, bg),
            greaterThanOrEqualTo(4.5),
            reason: why,
          );
        }
      }
    });

    test('สีไล่ต่างกันตามโปรไฟล์ และสว่าง/มืดต่างกัน', () {
      for (final b in Brightness.values) {
        final accents = {
          for (final p in VisionProfile.values)
            repo.gradientPaletteFor(p, b).accent.map(colorToHex).join(),
        };
        final buttons = {
          for (final p in VisionProfile.values)
            repo.gradientPaletteFor(p, b).button.map(colorToHex).join(),
        };
        final primaries = {
          for (final p in VisionProfile.values)
            repo.gradientTokensFor(p, b).primary,
        };
        expect(accents, hasLength(5), reason: b.name);
        expect(buttons, hasLength(5), reason: b.name);
        expect(primaries, hasLength(5), reason: b.name);
      }
      for (final p in VisionProfile.values) {
        expect(
          repo.gradientPaletteFor(p, Brightness.light).accent,
          isNot(repo.gradientPaletteFor(p, Brightness.dark).accent),
          reason: p.name,
        );
        expect(
          repo.gradientTokensFor(p, Brightness.light).background,
          isNot(repo.gradientTokensFor(p, Brightness.dark).background),
          reason: p.name,
        );
      }
    });

    test('protan/deuteran: แกนน้ำเงิน-เหลือง-ส้ม ไม่มีม่วง/ชมพู/เขียว', () {
      for (final p in [VisionProfile.protanopia, VisionProfile.deuteranopia]) {
        for (final b in Brightness.values) {
          final g = repo.gradientPaletteFor(p, b);
          for (final c in [...g.accent, ...g.button]) {
            final h = hueOf(c);
            final blue = h >= 195 && h <= 225;
            final yellowOrange = h >= 15 && h <= 60;
            expect(
              blue || yellowOrange,
              isTrue,
              reason: '${p.name}_${b.name} ${colorToHex(c)} hue $h',
            );
          }
          expect(hueOf(g.accent.first), inInclusiveRange(195, 225));
          expect(hueOf(g.accent.last), inInclusiveRange(15, 40));
        }
      }
    });

    test('tritan: แกนฟ้าอมเขียว-แดง ไม่มีน้ำเงิน/เหลือง', () {
      for (final b in Brightness.values) {
        final g = repo.gradientPaletteFor(VisionProfile.tritanopia, b);
        for (final c in [...g.accent, ...g.button]) {
          final h = hueOf(c);
          final teal = h >= 175 && h <= 190;
          final redPink = h >= 330 || h <= 10;
          expect(
            teal || redPink,
            isTrue,
            reason: 'tritanopia_${b.name} ${colorToHex(c)} hue $h',
          );
        }
        expect(hueOf(g.accent.first), inInclusiveRange(175, 190));
        expect(hueOf(g.accent.last), anyOf(greaterThan(330), lessThan(10)));
      }
    });

    test('achromat: สีเทาล้วน ไล่ความสว่างทางเดียว และแยกกันด้วยความสว่าง', () {
      for (final b in Brightness.values) {
        final t = repo.gradientTokensFor(VisionProfile.monochromacy, b);
        final g = repo.gradientPaletteFor(VisionProfile.monochromacy, b);
        final all = [
          ...g.accent,
          ...g.button,
          g.onGradient,
          ...t.toMap().values,
        ];
        for (final c in all) {
          expect(isGray(c), isTrue, reason: '${b.name} ${colorToHex(c)}');
        }
        for (final stops in [g.accent, g.button]) {
          final l = stops.map((c) => c.computeLuminance()).toList();
          final down = l[0] > l[1] && l[1] > l[2];
          final up = l[0] < l[1] && l[1] < l[2];
          expect(down || up, isTrue, reason: '${b.name} $l');
        }
        // ปุ่ม/แท็บที่เลือก แยกจากการ์ดด้วยความต่างความสว่าง ≥ 3:1
        expect(worstContrast(t.surface, g.button), greaterThanOrEqualTo(3));
        expect(contrastRatioOf(t.primary, t.secondary), greaterThan(1.4));
      }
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

    test('ธีมทดลอง: ปุ่มหลักไล่สี การ์ดมุมโค้ง 22 และความสว่างตามชุดสี', () {
      for (final c in allCombos) {
        final (p, b) = c;
        final theme = buildAppTheme(
          repo.gradientTokensFor(p, b),
          style: StyleTokens.gradient(repo.gradientPaletteFor(p, b)),
        );
        expect(theme.brightness, b, reason: comboName(c));
        expect(theme.filledButtonTheme.style!.backgroundBuilder, isNotNull);
        expect(theme.segmentedButtonTheme.style!.backgroundBuilder, isNotNull);
        final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(22));
        final track = theme.sliderTheme.trackShape! as GradientSliderTrackShape;
        expect(
          (track.gradient as LinearGradient).colors,
          repo.gradientPaletteFor(p, b).accent,
          reason: comboName(c),
        );
      }
    });
  });

  group('ปุ่ม/แท็บ/สไลเดอร์ใช้สีจากโปรไฟล์', () {
    setUpAll(loadAppFonts);

    for (final c in allCombos) {
      testWidgets(comboName(c), (tester) async {
        final (p, b) = c;
        final c1 = await makeContainer(
          prefs: {
            'settings.gradientTheme': true,
            'settings.visionProfile': p.name,
            'settings.themeMode': b.name,
          },
        );
        addTearDown(c1.dispose);
        final tokens = c1.read(colorTokensProvider(b));
        final style = c1.read(styleTokensProvider(b));
        final g = repo.gradientPaletteFor(p, b);
        expect(tokens, repo.gradientTokensFor(p, b));
        expect((style.buttonGradient! as LinearGradient).colors, g.button);
        expect((style.accentGradient! as LinearGradient).colors, g.accent);
        expect(style.onGradient, g.onGradient);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(tokens, style: style),
            home: Scaffold(
              body: Column(
                children: [
                  FilledButton(
                    key: const Key('filled'),
                    onPressed: () {},
                    child: const Text('A'),
                  ),
                  AppButton(label: 'B', onPressed: () {}),
                  SegmentedButton<int>(
                    key: const Key('tabs'),
                    segments: const [
                      ButtonSegment(value: 0, label: Text('1')),
                      ButtonSegment(value: 1, label: Text('2')),
                    ],
                    selected: const {0},
                    onSelectionChanged: (_) {},
                  ),
                  ChoiceChip(
                    key: const Key('chip'),
                    label: const Text('C'),
                    selected: true,
                    onSelected: (_) {},
                  ),
                  Slider(
                    key: const Key('slider'),
                    value: 0.5,
                    onChanged: (_) {},
                  ),
                  const AppProgressBar(value: 0.5),
                ],
              ),
            ),
          ),
        );

        List<Color>? fillOf(Finder parent) {
          final boxes = tester.widgetList<DecoratedBox>(
            find.descendant(of: parent, matching: find.byType(DecoratedBox)),
          );
          for (final box in boxes) {
            final d = box.decoration;
            final grad = d is ShapeDecoration
                ? d.gradient
                : d is BoxDecoration
                ? d.gradient
                : null;
            if (grad is LinearGradient) return grad.colors;
          }
          return null;
        }

        // ปุ่มหลัก (Material FilledButton): ไล่สีปุ่มของโปรไฟล์
        expect(fillOf(find.byKey(const Key('filled'))), g.button);
        // แท็บ/ชิปที่เลือก: พื้น button ของโปรไฟล์ ตัวอักษร onGradient
        final theme = Theme.of(tester.element(find.byKey(const Key('tabs'))));
        const sel = {WidgetState.selected};
        final seg = theme.segmentedButtonTheme.style!;
        expect(seg.backgroundColor!.resolve(sel), tokens.button);
        expect(seg.foregroundColor!.resolve(sel), g.onGradient);
        expect(seg.backgroundColor!.resolve({}), tokens.surface);
        expect(theme.chipTheme.selectedColor, tokens.button);
        final segText = tester.widget<Text>(find.text('1'));
        expect(
          segText.style?.color ??
              DefaultTextStyle.of(tester.element(find.text('1'))).style.color,
          g.onGradient,
        );
        expect(theme.chipTheme.color!.resolve(sel), tokens.button);
        // AppButton: ไล่สีปุ่มของโปรไฟล์ ตัวอักษร onGradient
        final ink = tester.widget<Ink>(
          find.byKey(const Key('appButtonGradient')),
        );
        expect(
          ((ink.decoration! as BoxDecoration).gradient! as LinearGradient)
              .colors,
          g.button,
        );
        final label = tester.widget<Text>(find.text('B'));
        final labelColor =
            label.style?.color ??
            DefaultTextStyle.of(tester.element(find.text('B'))).style.color;
        expect(labelColor, g.onGradient);
        // สไลเดอร์: แถบไล่สีเน้น ปุ่มหมุน onGradient
        final slider = SliderTheme.of(
          tester.element(find.byKey(const Key('slider'))),
        );
        expect(
          ((slider.trackShape! as GradientSliderTrackShape).gradient
                  as LinearGradient)
              .colors,
          g.accent,
        );
        expect(slider.thumbColor, g.onGradient);
        expect(slider.inactiveTrackColor, tokens.surfaceVariant);
        // แถบความคืบหน้า/กราฟ: ไล่สีเน้นของโปรไฟล์
        expect(
          fillOf(find.byKey(const Key('appProgressBarGradient'))),
          g.accent,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('เปลี่ยนโปรไฟล์ขณะเปิดธีมทดลอง สีไล่เปลี่ยนทันที', (
      tester,
    ) async {
      final c1 = await makeContainer(
        prefs: {'settings.gradientTheme': true, 'settings.themeMode': 'dark'},
      );
      addTearDown(c1.dispose);
      await tester.pumpWidget(buildApp(c1));
      await tester.pumpAndSettle();
      final list = find.byKey(const Key('dashboardList'));
      List<Color> accentAt() =>
          (styleAt(tester, list).accentGradient! as LinearGradient).colors;
      expect(accentAt(), palette.accent);
      await c1
          .read(visionProfileProvider.notifier)
          .select(VisionProfile.tritanopia);
      await tester.pumpAndSettle();
      expect(
        accentAt(),
        repo
            .gradientPaletteFor(VisionProfile.tritanopia, Brightness.dark)
            .accent,
      );
      expect(
        tokensAt(tester, list),
        repo.gradientTokensFor(VisionProfile.tritanopia, Brightness.dark),
      );
      expect(tester.takeException(), isNull);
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
        expect(
          tokensAt(tester, page),
          repo.gradientTokensFor(VisionProfile.normal, Brightness.light),
        );
        expect(
          Theme.of(tester.element(page)).brightness,
          Brightness.light,
          reason: 'ธีมทดลองตามโหมดสว่าง/มืดที่ผู้ใช้เลือก',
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
        expect(
          c2.read(styleTokensProvider(Brightness.light)).isGradient,
          isTrue,
        );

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
      expect(
        tokensAt(tester, page),
        repo.gradientTokensFor(VisionProfile.normal, Brightness.light),
      );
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
        expect(
          tokensAt(tester, list),
          repo.gradientTokensFor(profile, Brightness.light),
        );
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
