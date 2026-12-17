import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/navigation/feature_module.dart';
import 'package:colorsense_ai/core/navigation/feature_registry.dart';
import 'package:colorsense_ai/core/navigation/placeholder_module.dart';
import 'package:colorsense_ai/features/feature_list.dart';
import 'package:colorsense_ai/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

class _TestModule extends PlaceholderFeatureModule {
  const _TestModule({this.id = 'test_module', this.location = '/test-module'});

  @override
  final String id;

  @override
  final String location;

  @override
  String title(AppLocalizations l10n) => l10n.appTitle;

  @override
  IconData get icon => Icons.science_outlined;

  @override
  FeatureGroup get group => FeatureGroup.learning;

  @override
  bool get showOnDashboard => true;
}

void main() {
  group('FeatureRegistry', () {
    final registry = FeatureRegistry(featureModules);

    test('มี module ของหน้าจอ 01–10 ครบ', () {
      for (final id in [
        'welcome',
        'screening',
        'vision_profile',
        'dashboard',
        'smart_analysis',
        'food',
        'fashion',
        'traffic',
        'history',
        'settings',
      ]) {
        expect(registry.byId(id), isNotNull, reason: id);
      }
    });

    test('router มีเส้นทางของทุก module', () {
      final paths = registry.routes.whereType<GoRoute>().map((r) => r.path);
      for (final m in registry.modules) {
        expect(paths, contains(m.location));
      }
    });

    test('ปุ่มใหญ่คือวิเคราะห์สี และไม่ซ้ำกับการ์ด', () {
      expect(registry.primaryAction?.id, 'smart_analysis');
      expect(registry.dashboardModules.map((m) => m.id),
          isNot(contains('smart_analysis')));
      expect(registry.dashboardModules.map((m) => m.id),
          isNot(contains('dashboard')));
      expect(registry.collapsedModules.map((m) => m.id),
          isNot(contains('dashboard')));
    });

    test('เพิ่ม module ใหม่บรรทัดเดียวแล้วโผล่ในเมนู router และคำสั่ง', () {
      final extended = FeatureRegistry([...featureModules, const _TestModule()]);
      expect(extended.dashboardModules.map((m) => m.id), contains('test_module'));
      expect(extended.routes.whereType<GoRoute>().map((r) => r.path),
          contains('/test-module'));
    });

    test('id หรือ location ซ้ำต้องแจ้ง error', () {
      expect(
        () => FeatureRegistry([...featureModules, const _TestModule(id: 'history')]),
        throwsStateError,
      );
      expect(
        () => FeatureRegistry(
            [...featureModules, const _TestModule(location: '/history')]),
        throwsStateError,
      );
    });

    test('มีคำสั่ง Orb พื้นฐาน', () {
      final th = registry.orbCommands.expand((c) => c.keywordsTh);
      expect(th, containsAll(['วิเคราะห์สี', 'ประวัติ', 'ตั้งค่า']));
    });
  });

  group('deep link', () {
    test('แปลง colorsense:// เป็น location', () {
      expect(deepLinkToLocation(Uri.parse('colorsense://analyze')), '/analyze');
      expect(deepLinkToLocation(Uri.parse('colorsense://history')), '/history');
      expect(deepLinkToLocation(Uri.parse('colorsense://dev/theme')), '/dev/theme');
      expect(deepLinkToLocation(Uri.parse('colorsense://history?q=red')),
          '/history?q=red');
      expect(deepLinkToLocation(Uri.parse('colorsense://')), '/');
      expect(deepLinkToLocation(Uri.parse('/history')), isNull);
    });

    testWidgets('เปิด colorsense://history แล้วไปหน้าประวัติ', (tester) async {
      final c = await makeContainer(prefs: {'settings.language': 'en'});
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();

      c.read(appRouterProvider).go('colorsense://history');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'History'), findsOneWidget);
    });
  });
}
