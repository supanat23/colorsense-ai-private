import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 10 ตั้งค่า (หน้าชั่วคราว)
class SettingsModule extends PlaceholderFeatureModule {
  const SettingsModule();

  @override
  String get id => 'settings';

  @override
  String title(AppLocalizations l10n) => l10n.screenSettings;

  @override
  IconData get icon => Icons.settings_outlined;

  @override
  FeatureGroup get group => FeatureGroup.settings;

  @override
  String get location => '/settings';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleSettings;

  @override
  List<OrbCommand> get orbCommands => const [
        OrbCommand(
          id: 'open_settings',
          location: '/settings',
          keywordsTh: ['ตั้งค่า'],
          keywordsEn: ['settings', 'setting'],
        ),
      ];
}
