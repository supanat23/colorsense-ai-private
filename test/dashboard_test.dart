import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/widgets/app_button.dart';
import 'package:colorsense_ai/features/dashboard/dashboard_page.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/capture_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// ขนาดจอมือถือทั่วไป 360x740 dp
void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Dashboard สร้างปุ่มใหญ่ การ์ด และเมนูพับเก็บจาก registry', (
    tester,
  ) async {
    usePhoneView(tester);
    final c = await makeContainer(prefs: {'settings.language': 'en'});
    addTearDown(c.dispose);
    final registry = c.read(featureRegistryProvider);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byKey(const Key('primaryActionButton')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('primaryActionButton')),
        matching: find.text('Analyze color'),
      ),
      findsOneWidget,
    );

    expect(registry.dashboardModules, isNotEmpty);
    for (final m in registry.dashboardModules) {
      await tester.scrollUntilVisible(
        find.byKey(Key('dashboardCard_${m.id}')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(Key('dashboardCard_${m.id}')), findsOneWidget);
    }

    // เมนูพับเก็บ: ปิดอยู่ก่อน กดแล้วเห็นรายการ
    final firstMore = registry.collapsedModules.first;
    expect(find.byKey(Key('moreMenu_${firstMore.id}')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('collapsibleMenuHeader')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('collapsibleMenuHeader')));
    await tester.pumpAndSettle();
    for (final m in registry.collapsedModules) {
      await tester.scrollUntilVisible(
        find.byKey(Key('moreMenu_${m.id}')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
  });

  testWidgets('แตะการ์ดแล้วเปิดหน้าของ module และกดกลับได้', (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(
      prefs: {'settings.language': 'en'},
      // หน้ากล้องเรียก platform channel จริงไม่ได้ในเทสต์ จึงใช้บริการสิทธิ์ปลอม
      overrides: [
        permissionServiceProvider.overrideWithValue(_DeniedPermissions()),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('primaryActionButton')));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsNothing);
    expect(find.byType(CapturePage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('แสดง Vision Profile ปัจจุบัน', (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(
      prefs: {
        'settings.language': 'en',
        'settings.visionProfile': 'tritanopia',
      },
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tritanopia'), findsOneWidget);
  });

  testWidgets('ปุ่มใหญ่มีขนาดแตะอย่างน้อย 48x48 dp', (tester) async {
    usePhoneView(tester);
    final c = await makeContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byType(AppButton));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  for (final mode in ['light', 'dark']) {
    for (final lang in ['th', 'en']) {
      testWidgets('ไม่ overflow ที่ fontScale 1.6 ($mode, $lang)', (
        tester,
      ) async {
        usePhoneView(tester);
        final c = await makeContainer(
          prefs: {
            'settings.fontScale': 1.6,
            'settings.themeMode': mode,
            'settings.language': lang,
          },
        );
        addTearDown(c.dispose);
        await tester.pumpWidget(buildApp(c));
        await tester.pumpAndSettle();
        expect(
          Theme.of(tester.element(find.byType(DashboardPage))).brightness.name,
          mode,
        );

        await tester.scrollUntilVisible(
          find.byKey(const Key('collapsibleMenuHeader')),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('collapsibleMenuHeader')));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();

        // หน้าย่อยและหน้าทดสอบธีมก็ต้องไม่ล้น
        await tester.tap(find.byKey(const Key('moreMenu_dev_theme_preview')));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -6000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

class _DeniedPermissions implements PermissionService {
  @override
  Future<CameraPermission> cameraStatus() async => CameraPermission.denied;

  @override
  Future<CameraPermission> requestCamera() async => CameraPermission.denied;

  @override
  Future<bool> openSystemSettings() async => true;
}
