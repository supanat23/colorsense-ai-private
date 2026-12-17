import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 02 คัดกรองสายตาเบื้องต้น (หน้าชั่วคราว)
class ScreeningModule extends PlaceholderFeatureModule {
  const ScreeningModule();

  @override
  String get id => 'screening';

  @override
  String title(AppLocalizations l10n) => l10n.screenScreening;

  @override
  IconData get icon => Icons.remove_red_eye_outlined;

  @override
  FeatureGroup get group => FeatureGroup.learning;

  @override
  String get location => '/screening';

  @override
  bool get showOnDashboard => false;

  @override
  String? disclaimer(AppLocalizations l10n) => l10n.disclaimerScreening;
}
