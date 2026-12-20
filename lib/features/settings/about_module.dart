import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'about_page.dart';

/// หน้าเกี่ยวกับแอป: แหล่งที่มาของ ColorSym และหลักการวัดสี
class AboutModule extends FeatureModule {
  const AboutModule();

  @override
  String get id => 'about';

  @override
  String title(AppLocalizations l10n) => l10n.screenAbout;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleAbout;

  @override
  IconData get icon => Icons.info_outline;

  @override
  FeatureGroup get group => FeatureGroup.settings;

  @override
  String get location => '/about';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const AboutPage(),
    ),
  ];

  @override
  bool get showOnDashboard => false;

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_about',
      location: '/about',
      keywordsTh: ['เกี่ยวกับ', 'แหล่งที่มา', 'ข้อมูลแอป', 'ผู้พัฒนา'],
      keywordsEn: ['about', 'credits', 'app info'],
    ),
  ];
}
