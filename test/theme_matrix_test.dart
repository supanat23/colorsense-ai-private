// Dashboard, หน้าผลวิเคราะห์ และ Settings ต้องไม่ overflow
// ใน 10 ธีม (5 Vision Profile × Light/Dark) × fontScale 1.0 และ 1.6
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'capture_harness.dart';
import 'font_helpers.dart';
import 'helpers.dart';

const _modes = ['light', 'dark'];
const _scales = [1.0, 1.6];

/// เลื่อนรายการลงจนสุด (สร้างทุกแถวของ lazy list) แล้วตรวจว่าไม่มี exception
Future<void> scrollThrough(WidgetTester tester, Finder scrollable) async {
  for (var i = 0; i < 12; i++) {
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
  }
}

void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  // ใช้ฟอนต์จริงของแอป (กว้าง/สูงกว่าฟอนต์ทดสอบ) เพื่อให้ตรวจ overflow ตรงกับเครื่องจริง
  setUpAll(loadAppFonts);

  for (final profile in VisionProfile.values) {
    for (final mode in _modes) {
      for (final scale in _scales) {
        final name = '${profile.name}/$mode/×$scale';
        final prefs = <String, Object>{
          'settings.visionProfile': profile.name,
          'settings.themeMode': mode,
          'settings.fontScale': scale,
          'settings.language': 'th',
        };

        testWidgets('Dashboard ไม่ overflow ($name)', (tester) async {
          usePhone(tester);
          final c = await makeContainer(prefs: prefs);
          addTearDown(c.dispose);
          await tester.pumpWidget(buildApp(c));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final tokens = tester
              .element(find.byKey(const Key('dashboardList')))
              .tokens;
          expect(tokens, isNotNull);
          for (final tab in ['helpers', 'learn', 'mine']) {
            await openHomeTab(tester, tab);
            expect(tester.takeException(), isNull, reason: tab);
          }
          await tester.scrollUntilVisible(
            find.byKey(const Key('collapsibleMenuHeader')),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(find.byKey(const Key('collapsibleMenuHeader')));
          await tester.pumpAndSettle();
          await scrollThrough(tester, find.byType(Scrollable).first);
        });

        testWidgets('หน้าผลวิเคราะห์ไม่ overflow ($name)', (tester) async {
          await openCapture(
            tester,
            language: 'th',
            themeMode: mode,
            fontScale: scale,
            prefs: {'settings.visionProfile': profile.name},
          );
          await tester.tap(find.byKey(const Key('galleryButton')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('hexText')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await scrollThrough(
            tester,
            find.byType(Scrollable).hitTestable().first,
          );
        });

        testWidgets('Settings ไม่ overflow ($name)', (tester) async {
          usePhone(tester);
          final c = await makeContainer(prefs: prefs);
          addTearDown(c.dispose);
          await tester.pumpWidget(buildApp(c));
          await tester.pumpAndSettle();
          c.read(appRouterProvider).push('/settings');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await scrollThrough(
            tester,
            find.byType(Scrollable).hitTestable().first,
          );
        });
      }
    }
  }
}
