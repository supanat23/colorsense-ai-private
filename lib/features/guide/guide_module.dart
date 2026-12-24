import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'guide_page.dart';

/// คู่มือสั้น ๆ เปิดเองเมื่ออยากดู (ปุ่มบนหน้าหลักและในตั้งค่า) ไม่เปิดขึ้นมาเอง
class GuideModule extends FeatureModule {
  const GuideModule();

  static const String path = '/guide';

  @override
  String get id => 'guide';

  @override
  String title(AppLocalizations l10n) => l10n.screenGuide;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.guideIntro;

  @override
  IconData get icon => Icons.help_outline;

  @override
  FeatureGroup get group => FeatureGroup.system;

  @override
  String get location => path;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const GuidePage(),
    ),
  ];

  @override
  bool get showOnDashboard => false;

  /// มีปุ่มของตัวเองบนหน้าหลักแล้ว
  @override
  bool get showInMenu => false;

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'open_guide',
      location: path,
      keywordsTh: ['คู่มือ', 'วิธีใช้แอป', 'วิธีใช้งานแอป', 'เปิดวิธีใช้'],
      keywordsEn: ['user guide', 'open guide', 'how to use the app'],
    ),
  ];
}
