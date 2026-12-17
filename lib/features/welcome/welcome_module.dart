import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'welcome_page.dart';

/// Screen 01 Welcome และเลือกภาษา
class WelcomeModule extends FeatureModule {
  const WelcomeModule();

  @override
  String get id => 'welcome';

  @override
  String title(AppLocalizations l10n) => l10n.screenWelcome;

  @override
  IconData get icon => Icons.translate;

  @override
  FeatureGroup get group => FeatureGroup.system;

  @override
  String get location => '/welcome';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const WelcomePage(),
    ),
  ];

  @override
  bool get showOnDashboard => false;

  /// หน้าแรกของ onboarding ยังไม่แสดง CS Orb
  @override
  bool get showOrb => false;
}
