// ตรวจการเข้าถึงสำหรับ TalkBack / VoiceOver ด้วย accessibility guideline ของ flutter_test
// - ทุกจุดที่แตะได้มีชื่อ (labeledTapTargetGuideline)
// - ขนาดแตะอย่างน้อย 48x48 dp (androidTapTargetGuideline) และ 44x44 pt (iOSTapTargetGuideline)
// - ปุ่มหลักมี semantics label ที่อ่านได้ถูกต้อง
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'helpers.dart';

void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// ตรวจ guideline ทั้งหมดของหน้าที่แสดงอยู่ เลื่อนไปทีละช่วงจนสุดรายการ
Future<void> checkGuidelines(WidgetTester tester) async {
  for (var page = 0; page < 8; page++) {
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    final scrollables = find.byType(Scrollable).hitTestable();
    if (scrollables.evaluate().isEmpty) return;
    final state = tester.state<ScrollableState>(scrollables.first);
    if (state.position.pixels >= state.position.maxScrollExtent) return;
    await tester.drag(scrollables.first, const Offset(0, -500));
    await tester.pumpAndSettle();
  }
}

/// label ของ semantics node ที่ครอบ widget นี้ (รวม label ของลูกที่ถูกรวมเข้ามา)
String labelOf(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData().label;

void main() {
  for (final lang in ['th', 'en']) {
    testWidgets('Dashboard: ทุกปุ่มมีชื่อและแตะได้ ≥ 48 dp ($lang)', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      final c = await makeContainer(prefs: {'settings.language': lang});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();

      final th = lang == 'th';
      expect(
        labelOf(tester, find.byKey(const Key('primaryActionButton'))),
        contains(th ? 'วิเคราะห์สี' : 'Analyze color'),
      );
      expect(
        labelOf(tester, find.byKey(const Key('csOrb'))),
        contains('CS Orb'),
      );
      await checkGuidelines(tester);
      for (final (tab, id) in [
        ('helpers', 'fashion'),
        ('helpers', 'traffic'),
        ('helpers', 'food'),
        ('learn', 'library'),
        ('mine', 'history'),
      ]) {
        await openHomeTab(tester, tab);
        final card = find.byKey(Key('dashboardCard_$id'));
        expect(labelOf(tester, card), isNotEmpty, reason: id);
      }
      await tester.scrollUntilVisible(
        find.byKey(const Key('collapsibleMenuHeader')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('collapsibleMenuHeader')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await checkGuidelines(tester);
      handle.dispose();
    });

    testWidgets('หน้าผลวิเคราะห์: ทุกปุ่มมีชื่อและแตะได้ ≥ 48 dp ($lang)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openCapture(tester, language: lang);
      await checkGuidelines(tester);
      await tester.tap(find.byKey(const Key('galleryButton')));
      await tester.pumpAndSettle();
      expect(
        labelOf(tester, find.byKey(const Key('photoTapArea'))),
        isNotEmpty,
      );
      await checkGuidelines(tester);
      handle.dispose();
    });

    testWidgets('Settings: ทุกปุ่มมีชื่อและแตะได้ ≥ 48 dp ($lang)', (
      tester,
    ) async {
      usePhone(tester);
      final handle = tester.ensureSemantics();
      final c = await makeContainer(prefs: {'settings.language': lang});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      c.read(appRouterProvider).push('/settings');
      await tester.pumpAndSettle();
      await checkGuidelines(tester);
      handle.dispose();
    });
  }
}
