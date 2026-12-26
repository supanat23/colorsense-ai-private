import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// จอที่มีรอยบากและแถบนำทางของระบบ: ข้อความและปุ่มต้องไม่อยู่ใต้ส่วนนั้น
void main() {
  // (ชื่อ, ขนาดจอ dp, ขอบที่ระบบใช้ dp)
  const screens = [
    ('แนวตั้ง', Size(360, 740), EdgeInsets.only(top: 40, bottom: 48)),
    (
      'แนวนอน',
      Size(740, 360),
      EdgeInsets.only(top: 24, left: 44, right: 48, bottom: 21),
    ),
  ];

  /// ทุกข้อความและไอคอนที่เห็นต้องอยู่ในเขตปลอดภัยด้านข้าง
  /// และเมื่อเลื่อนสุดแล้วต้องไม่เหลืออะไรใต้แถบนำทางด้านล่าง
  Future<void> check(
    WidgetTester tester,
    Size size,
    EdgeInsets insets,
    String reason,
  ) async {
    final lists = find.byType(Scrollable).hitTestable();
    if (lists.evaluate().isNotEmpty) {
      for (var i = 0; i < 40; i++) {
        final p = tester.state<ScrollableState>(lists.first).position;
        if (p.pixels >= p.maxScrollExtent) break;
        p.jumpTo(p.maxScrollExtent);
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull, reason: reason);
    final safe = insets.deflateRect(Offset.zero & size);
    for (final e
        in find
            .byWidgetPredicate((w) => w is RichText || w is Card)
            .hitTestable()
            .evaluate()) {
      // แถวที่เลื่อนแนวนอนได้ล้นขอบเป็นปกติ
      final scroll = Scrollable.maybeOf(e, axis: Axis.horizontal);
      if (scroll != null) continue;
      final box = e.renderObject! as RenderBox;
      final r = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      final what =
          '$reason ${box is RenderParagraph ? box.text.toPlainText() : e.widget}';
      expect(r.left, greaterThanOrEqualTo(safe.left - 0.5), reason: what);
      expect(r.right, lessThanOrEqualTo(safe.right + 0.5), reason: what);
      expect(r.bottom, lessThanOrEqualTo(safe.bottom + 0.5), reason: what);
    }
  }

  for (final (name, size, insets) in screens) {
    Future<dynamic> open(WidgetTester tester, {bool hint = false}) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      final padding = FakeViewPadding(
        left: insets.left * 3,
        top: insets.top * 3,
        right: insets.right * 3,
        bottom: insets.bottom * 3,
      );
      tester.view.padding = padding;
      tester.view.viewPadding = padding;
      addTearDown(tester.view.reset);
      final c = await makeContainer(
        prefs: {'settings.language': 'th', 'settings.cameraHintSeen': !hint},
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      return c;
    }

    for (final path in [
      '/food',
      '/guide',
      '/library',
      '/vision-profile',
      '/settings/stats',
      '/library/basics',
      '/settings',
      '/privacy',
      '/about',
      '/history',
      '/chat',
      '/screening',
    ]) {
      testWidgets('$path อยู่ในเขตปลอดภัย ($name)', (tester) async {
        final c = await open(tester);
        c.read(appRouterProvider).push(path);
        await tester.pumpAndSettle();
        await check(tester, size, insets, path);
      });
    }

    testWidgets('หน้าหลัก แถบล่าง และเมนูกดค้างอยู่ในเขตปลอดภัย ($name)', (
      tester,
    ) async {
      await open(tester);
      for (final tab in ['home', 'helpers', 'learn', 'mine']) {
        await openHomeTab(tester, tab);
        await check(tester, size, insets, tab);
      }
      await tester.longPress(find.byKey(const Key('primaryActionButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cameraMenu')), findsOneWidget);
      await check(tester, size, insets, 'cameraMenu');
    });

    testWidgets('คำแนะนำครั้งแรกอยู่ในเขตปลอดภัย ($name)', (tester) async {
      await open(tester, hint: true);
      expect(find.byKey(const Key('cameraHint')), findsOneWidget);
      await check(tester, size, insets, 'cameraHint');
    });
  }
}
