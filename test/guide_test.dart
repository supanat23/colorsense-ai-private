// คู่มือในแอป: ไม่เปิดเอง หาเจอง่าย สั้น และมีคำเตือนครบ
import 'package:colorsense_ai/features/guide/guide_page.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility_test.dart' show checkGuidelines;
import 'font_helpers.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> open(
    WidgetTester tester, {
    String lang = 'th',
    String mode = 'light',
    double scale = 1.0,
  }) async {
    tester.view.physicalSize = const Size(1080, 2220);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = await makeContainer(
      prefs: {
        'settings.language': lang,
        'settings.themeMode': mode,
        'settings.fontScale': scale,
      },
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
  }

  for (final lang in ['th', 'en']) {
    test('สั้นทุกหัวข้อ และมีคำเตือนที่จำเป็น ($lang)', () {
      final l10n = lookupAppLocalizations(Locale(lang));
      final topics = {
        for (final (_, list) in guideSections(l10n))
          for (final t in list) t.id: t,
      };
      for (final t in topics.values) {
        expect(t.steps, isNotEmpty);
        expect(t.steps.length, lessThanOrEqualTo(4), reason: t.id);
        if (t.stepIcons != null) {
          expect(t.stepIcons!.length, t.steps.length);
        }
      }
      expect(topics['food']!.warning, l10n.disclaimerFood);
      expect(topics['traffic']!.warning, l10n.disclaimerTraffic);
      expect(topics['vision']!.warning, l10n.disclaimerScreening);
    });
  }

  testWidgets('ไม่เปิดเอง กดปุ่มที่หน้าหลักแล้วกางอ่านและไปหน้าจริงได้', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(GuidePage), findsNothing);
    await tester.tap(find.byKey(const Key('guideButton')).hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(GuidePage), findsOneWidget);

    final l10n = lookupAppLocalizations(const Locale('th'));
    expect(find.text(l10n.guideVision1), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('guideTopic_vision')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(l10n.screenVisionProfile));
    await tester.pumpAndSettle();
    expect(find.text(l10n.guideVision1), findsOneWidget);
    final go = find.byKey(const Key('guideOpen_vision'));
    await tester.ensureVisible(go);
    await tester.pumpAndSettle();
    await tester.tap(go);
    await tester.pumpAndSettle();
    expect(find.byType(GuidePage), findsNothing);
    expect(find.text(l10n.screenVisionProfile), findsWidgets);
  });

  testWidgets('เปิดจากหน้าตั้งค่าได้', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('dashboardCard_settings')));
    await tester.pumpAndSettle();
    final tile = find.byKey(const Key('guideTile'));
    await tester.scrollUntilVisible(
      tile,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(tile), alignment: 0.4);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(GuidePage), findsOneWidget);
  });

  testWidgets('ทุกปุ่ม "ไปที่" มีหน้าปลายทางจริง', (tester) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('guideButton')).hitTestable());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(GuidePage));
    final config = GoRouter.of(context).configuration;
    for (final (_, list) in guideSections(AppLocalizations.of(context))) {
      for (final t in list) {
        if (t.open case (_, final path)) {
          expect(
            config.findMatch(Uri.parse(path)).isError,
            isFalse,
            reason: path,
          );
        }
      }
    }
  });

  for (final lang in ['th', 'en']) {
    for (final (mode, scale) in [('light', 1.0), ('dark', 1.6)]) {
      testWidgets('กางทุกหัวข้อไม่ล้น อ่านชัด ($lang $mode x$scale)', (
        tester,
      ) async {
        await open(tester, lang: lang, mode: mode, scale: scale);
        await tester.tap(find.byKey(const Key('guideButton')).hitTestable());
        await tester.pumpAndSettle();
        await checkGuidelines(tester);
        // checkGuidelines เลื่อนลงไปแล้ว กลับขึ้นบนสุดก่อน
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .jumpTo(0);
        await tester.pumpAndSettle();
        final ids = [
          for (final (_, list) in guideSections(
            lookupAppLocalizations(Locale(lang)),
          ))
            for (final t in list) t.id,
        ];
        for (final id in ids) {
          final tile = find.byKey(Key('guideTopic_$id'));
          await tester.scrollUntilVisible(
            tile,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await Scrollable.ensureVisible(tester.element(tile), alignment: 0.1);
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(of: tile, matching: find.byType(ListTile)),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: id);
        }
        await checkGuidelines(tester);
      });
    }
  }
}
