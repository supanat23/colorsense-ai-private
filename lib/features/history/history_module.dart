import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 09 ประวัติ (หน้าชั่วคราว)
class HistoryModule extends PlaceholderFeatureModule {
  const HistoryModule();

  @override
  String get id => 'history';

  @override
  String title(AppLocalizations l10n) => l10n.screenHistory;

  @override
  IconData get icon => Icons.history;

  @override
  FeatureGroup get group => FeatureGroup.history;

  @override
  String get location => '/history';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleHistory;

  @override
  List<OrbCommand> get orbCommands => const [
        OrbCommand(
          id: 'open_history',
          location: '/history',
          keywordsTh: ['ประวัติ', 'ผลที่ผ่านมา'],
          keywordsEn: ['history'],
        ),
      ];
}
