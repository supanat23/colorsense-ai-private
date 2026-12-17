import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 01 Welcome และเลือกภาษา (หน้าชั่วคราว)
class WelcomeModule extends PlaceholderFeatureModule {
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
  bool get showOnDashboard => false;
}
