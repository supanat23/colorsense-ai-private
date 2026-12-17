import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'dashboard_page.dart';

/// Screen 04 Dashboard (หน้าหลัก)
class DashboardModule extends FeatureModule {
  const DashboardModule();

  @override
  String get id => 'dashboard';

  @override
  String title(AppLocalizations l10n) => l10n.screenDashboard;

  @override
  IconData get icon => Icons.home_outlined;

  @override
  FeatureGroup get group => FeatureGroup.system;

  @override
  String get location => '/';

  @override
  List<RouteBase> get routes => [
        GoRoute(
          path: '/',
          name: id,
          builder: (context, state) => const DashboardPage(),
        ),
      ];

  @override
  bool get showOnDashboard => false;

  @override
  bool get showInMenu => false;
}
