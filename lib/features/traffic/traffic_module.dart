import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 08 ผู้ช่วยสัญญาณไฟจราจร (หน้าชั่วคราว)
class TrafficModule extends PlaceholderFeatureModule {
  const TrafficModule();

  @override
  String get id => 'traffic';

  @override
  String title(AppLocalizations l10n) => l10n.screenTraffic;

  @override
  IconData get icon => Icons.traffic_outlined;

  @override
  FeatureGroup get group => FeatureGroup.dailyLife;

  @override
  String get location => '/traffic';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleTraffic;

  @override
  String? disclaimer(AppLocalizations l10n) => l10n.disclaimerTraffic;
}
