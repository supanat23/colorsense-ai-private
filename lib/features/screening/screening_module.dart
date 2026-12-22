import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'presentation/screening_page.dart';

/// Screen 02 คัดกรองการมองเห็นสีเบื้องต้น (ไม่ใช่การวินิจฉัยทางการแพทย์)
class ScreeningModule extends FeatureModule {
  const ScreeningModule();

  @override
  String get id => 'screening';

  @override
  String title(AppLocalizations l10n) => l10n.screenScreening;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideScreening;

  @override
  IconData get icon => Icons.pin_outlined;

  @override
  FeatureGroup get group => FeatureGroup.vision;

  @override
  String get location => '/screening';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const ScreeningPage(),
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_screening',
      location: '/screening',
      keywordsTh: [
        'ทดสอบตาบอดสี',
        'คัดกรองสายตา',
        'ทดสอบสายตา',
        'ตาบอดสี',
        'คัดกรอง',
        'ทดสอบการมองเห็นสี',
      ],
      keywordsEn: ['color blind test', 'eye test', 'screening', 'vision test'],
    ),
  ];

  @override
  bool get showOnDashboard => true;

  /// แบบคัดกรองต้องไม่มีสิ่งรบกวนบนจอ
  @override
  bool get showOrb => false;
}
