import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 06 อาหาร (หน้าชั่วคราว)
class FoodModule extends PlaceholderFeatureModule {
  const FoodModule();

  @override
  String get id => 'food';

  @override
  String title(AppLocalizations l10n) => l10n.screenFood;

  @override
  IconData get icon => Icons.restaurant_outlined;

  @override
  FeatureGroup get group => FeatureGroup.dailyLife;

  @override
  String get location => '/food';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleFood;

  @override
  String? disclaimer(AppLocalizations l10n) => l10n.disclaimerFood;

  @override
  OfflineSupport get offlineSupport =>
      OfflineSupport.partial((l10n) => l10n.offlineFoodLimitation);
}
