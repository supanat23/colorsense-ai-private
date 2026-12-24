// การจัดวางปุ่ม: หน้าหลักเห็นครบโดยแทบไม่ต้องเลื่อน แถบปุ่มหน้าผล และการลากน้องหมึก
import 'package:colorsense_ai/core/orb/cs_orb.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'helpers.dart';

void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('หน้าหลัก: เห็นทุกหมวดในจอเดียวโดยไม่ต้องเลื่อน', (tester) async {
    usePhone(tester);
    final c = await makeContainer(prefs: {'settings.language': 'th'});
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    for (final id in ['food', 'traffic', 'history', 'library', 'game']) {
      expect(
        find.byKey(Key('dashboardCard_$id')).hitTestable(),
        findsOneWidget,
        reason: id,
      );
    }
    expect(
      find.byKey(const Key('dashboardCard_settings')).hitTestable(),
      findsOneWidget,
    );
  });

  for (final path in ['/analyze', '/fashion', '/traffic', '/food/mango']) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('หน้าผล $path x$scale: ปุ่มเห็นทันทีไม่ต้องเลื่อน', (
        tester,
      ) async {
        await openCapture(tester, language: 'th', fontScale: scale, path: path);
        await tester.tap(find.byKey(const Key('galleryButton')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final key in [
          'retakeButton',
          'saveButton',
          'pickAnotherButton',
          if (path != '/fashion') 'speakAgainButton',
        ]) {
          final f = find.byKey(Key(key));
          expect(f.hitTestable(), findsOneWidget, reason: key);
          expect(tester.getSize(f).height, greaterThanOrEqualTo(48));
        }
      });
    }
  }

  testWidgets('ลากน้องหมึกไปขอบซ้ายได้ และยังแตะได้', (tester) async {
    usePhone(tester);
    final c = await makeContainer(prefs: {'settings.language': 'th'});
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    final orb = find.byKey(const Key('csOrb'));
    final before = tester.getCenter(orb);
    await tester.drag(orb, const Offset(-250, -200));
    await tester.pumpAndSettle();
    final after = tester.getCenter(orb);
    expect(c.read(orbPlaceProvider).left, isTrue);
    expect(after.dx, lessThan(180));
    expect(after.dy, lessThan(before.dy - 100));
    // ลากเกินขอบบนก็ยังอยู่ในจอ
    await tester.drag(orb, const Offset(300, -2000));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(orb).dy, greaterThan(kToolbarHeight));
    expect(tester.getCenter(orb).dx, before.dx);
    await tester.tap(orb);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('orbShortcutPanel')), findsOneWidget);
  });
}
