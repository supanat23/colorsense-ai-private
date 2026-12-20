import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'privacy_page.dart';

/// หน้านโยบายข้อมูล (เปิดจากหน้าตั้งค่า)
class PrivacyModule extends FeatureModule {
  const PrivacyModule();

  @override
  String get id => 'privacy';

  @override
  String title(AppLocalizations l10n) => l10n.screenPrivacy;

  @override
  IconData get icon => Icons.privacy_tip_outlined;

  @override
  FeatureGroup get group => FeatureGroup.settings;

  @override
  String get location => '/privacy';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const PrivacyPage(),
    ),
  ];

  @override
  bool get showOnDashboard => false;

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_privacy',
      location: '/privacy',
      keywordsTh: [
        'นโยบายข้อมูล',
        'ความเป็นส่วนตัว',
        'ข้อมูลส่วนตัว',
        'นโยบาย',
      ],
      keywordsEn: ['privacy', 'data policy', 'privacy policy'],
    ),
  ];
}
