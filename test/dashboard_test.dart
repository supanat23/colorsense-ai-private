import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/features/dashboard/dashboard_page.dart';
import 'package:colorsense_ai/core/device/permission_service.dart';
import 'package:colorsense_ai/features/smart_analysis/presentation/capture_page.dart';
import 'package:colorsense_ai/core/orb/cs_orb.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/core/theme/vision_profile_l10n.dart';
import 'package:colorsense_ai/features/history/presentation/history_page.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:flutter/services.dart';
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
    // หน้าแรกโล่ง: ฟีเจอร์อื่นยังไม่แสดงจนกว่าจะกดหัวข้อ
    expect(find.byKey(const Key('dashboardCard_food')), findsNothing);
    await openHomeTab(tester, 'mine');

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
    await openHomeTab(tester, 'mine');
    final row = find.byKey(const Key('dashboardCard_vision_profile'));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(
      find.descendant(
        of: row,
        matching: find.text(visionProfileLabel(l10n, VisionProfile.tritanopia)),
      ),
      findsOneWidget,
    );
  });

  testWidgets('หัวข้อที่แถบล่าง: กดแล้วเห็นฟีเจอร์ในหมวด ครบทุกตัว', (
    tester,
  ) async {
    usePhoneView(tester);
    final c = await makeContainer(prefs: {'settings.language': 'th'});
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    const tabs = {
      'helpers': ['food', 'fashion', 'traffic'],
      'learn': ['library', 'game', 'chat'],
      'mine': ['history', 'vision_profile', 'screening'],
    };
    final seen = <String>{'settings'};
    for (final MapEntry(key: tab, value: ids) in tabs.entries) {
      await openHomeTab(tester, tab);
      for (final id in ids) {
        // เห็นทั้งหมดโดยไม่ต้องเลื่อน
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
      seen.addAll(ids);
    }
    final all = c.read(featureRegistryProvider).dashboardModules;
    expect(all.map((m) => m.id).toSet().difference(seen), isEmpty);
  });

  testWidgets('กลับจากฟีเจอร์แล้วยังอยู่หัวข้อเดิม ย้อนอีกทีไปหน้าแรก', (
    tester,
  ) async {
    usePhoneView(tester);
    final c = await makeContainer(prefs: {'settings.language': 'th'});
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    await openHomeTab(tester, 'learn');
    await tester.tap(find.byKey(const Key('dashboardCard_library')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dashboardCard_library')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('primaryActionButton')), findsOneWidget);
    expect(find.byKey(const Key('homeBackHint')), findsNothing);
  });

  testWidgets('น้องหมึกลอยเหนือแถบล่าง ไม่บังหัวข้อ', (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(prefs: {'settings.language': 'th'});
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byKey(const Key('homeBar')));
    final home = tester.getRect(find.byKey(const Key('csOrb')));
    expect(home.bottom, lessThanOrEqualTo(bar.top));
    // หน้าอื่นไม่มีแถบ น้องหมึกกลับลงมุมล่าง
    c.read(appRouterProvider).push('/settings');
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('csOrb'))).bottom,
      greaterThan(home.bottom),
    );
  });

  group('ปุ่มย้อนของมือถือ', () {
    /// จำนวนครั้งที่แอปสั่งปิดตัวเอง
    int exits(WidgetTester tester, List<MethodCall> calls) =>
        calls.where((c) => c.method == 'SystemNavigator.pop').length;

    List<MethodCall> recordPlatform(WidgetTester tester) {
      final calls = <MethodCall>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      return calls;
    }

    Future<void> back(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('หน้าหลัก: ครั้งแรกเตือน ครั้งที่สองจึงออก', (tester) async {
      usePhoneView(tester);
      final calls = recordPlatform(tester);
      final c = await makeContainer(prefs: {'settings.language': 'th'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('homeTitle')),
          matching: find.byIcon(Icons.home),
        ),
        findsOneWidget,
      );

      await back(tester);
      expect(exits(tester, calls), 0);
      expect(find.byKey(const Key('homeBackHint')), findsOneWidget);
      expect(find.byType(DashboardPage), findsOneWidget);

      await back(tester);
      expect(exits(tester, calls), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('อยู่ในฟีเจอร์: ย้อนกลับหน้าหลัก ไม่ออกจากแอป', (tester) async {
      usePhoneView(tester);
      final calls = recordPlatform(tester);
      final c = await makeContainer(prefs: {'settings.language': 'th'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      for (final path in [
        '/history',
        '/settings',
        '/chat',
        '/vision-profile',
      ]) {
        c.read(appRouterProvider).push(path);
        await tester.pumpAndSettle();
        expect(find.byType(DashboardPage), findsNothing, reason: path);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(DashboardPage), findsOneWidget, reason: path);
        expect(find.byKey(const Key('homeBackHint')), findsNothing);
      }
      expect(exits(tester, calls), 0);
    });

    testWidgets('เปิดหน้าอื่นเป็นหน้าแรก: ย้อนแล้วไปหน้าหลักก่อน', (
      tester,
    ) async {
      usePhoneView(tester);
      final calls = recordPlatform(tester);
      final c = await makeContainer(prefs: {'settings.language': 'th'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      for (final path in ['/history', '/chat', '/traffic', '/screening']) {
        c.read(appRouterProvider).go(path);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(DashboardPage), findsNothing, reason: path);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(DashboardPage), findsOneWidget, reason: path);
      }
      expect(exits(tester, calls), 0);
      expect(find.byType(HistoryPage), findsNothing);
      expect(find.byType(CsOrb), findsOneWidget);
    });
  });

  testWidgets('ปุ่มใหญ่มีขนาดแตะอย่างน้อย 48x48 dp', (tester) async {
    usePhoneView(tester);
    final c = await makeContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byKey(const Key('primaryActionButton')));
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
