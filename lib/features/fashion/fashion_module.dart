import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 07 จับคู่สีเสื้อผ้า (หน้าชั่วคราว)
class FashionModule extends PlaceholderFeatureModule {
  const FashionModule();

  @override
  String get id => 'fashion';

  @override
  String title(AppLocalizations l10n) => l10n.screenFashion;

  @override
  IconData get icon => Icons.checkroom_outlined;

  @override
  FeatureGroup get group => FeatureGroup.dailyLife;

  @override
  String get location => '/fashion';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleFashion;
}
