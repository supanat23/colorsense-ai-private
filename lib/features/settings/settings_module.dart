import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'settings_page.dart';
import 'usage_stats_page.dart';

/// Screen 10 ตั้งค่า
class SettingsModule extends FeatureModule {
  const SettingsModule();

  @override
  String get id => 'settings';

  @override
  String title(AppLocalizations l10n) => l10n.screenSettings;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideSettings;

  @override
  IconData get icon => Icons.settings_outlined;

  @override
  FeatureGroup get group => FeatureGroup.settings;

  @override
  String get location => '/settings';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const SettingsPage(),
      routes: [
        GoRoute(
          path: 'stats',
          builder: (context, state) => const UsageStatsPage(),
        ),
      ],
    ),
  ];

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleSettings;

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_settings',
      location: '/settings',
      keywordsTh: ['ตั้งค่า', 'การตั้งค่า', 'เซ็ตติ้ง', 'เซตติ้ง', 'ปรับแต่ง'],
      keywordsEn: ['settings', 'setting', 'preferences', 'options'],
    ),
  ];

  @override
  List<OrbShortcut> get orbShortcuts => [
    OrbShortcut(
      id: 'open_settings',
      icon: Icons.settings_outlined,
      label: (l10n) => l10n.orbShortcutSettings,
      location: location,
      order: 40,
    ),
  ];
}
