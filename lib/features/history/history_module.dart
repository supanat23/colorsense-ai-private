import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'presentation/history_page.dart';

/// Screen 09 ประวัติการวิเคราะห์
class HistoryModule extends FeatureModule {
  const HistoryModule();

  @override
  String get id => 'history';

  @override
  String title(AppLocalizations l10n) => l10n.screenHistory;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideHistory;

  @override
  IconData get icon => Icons.history;

  @override
  FeatureGroup get group => FeatureGroup.history;

  @override
  String get location => '/history';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const HistoryPage(),
    ),
  ];

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleHistory;

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_history',
      location: '/history',
      keywordsTh: [
        'ประวัติ',
        'ผลที่ผ่านมา',
        'ผลเก่า',
        'ย้อนหลัง',
        'ที่บันทึกไว้',
        'ฮิสตอรี่',
      ],
      keywordsEn: ['history', 'past results', 'saved results', 'recent'],
    ),
  ];

  @override
  List<OrbShortcut> get orbShortcuts => [
    OrbShortcut(
      id: 'open_history',
      icon: Icons.history,
      label: (l10n) => l10n.orbShortcutHistory,
      location: location,
      order: 30,
    ),
  ];
}
