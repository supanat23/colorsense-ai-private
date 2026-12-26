import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import '../smart_analysis/presentation/capture_page.dart';
import 'presentation/fashion_result_view.dart';

/// Screen 07 จับคู่สีเสื้อผ้า (ทำงานออฟไลน์ทั้งหมด)
class FashionModule extends FeatureModule {
  const FashionModule();

  @override
  String get id => 'fashion';

  @override
  String title(AppLocalizations l10n) => l10n.screenFashion;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideFashion;

  @override
  IconData get icon => Icons.checkroom_outlined;

  @override
  FeatureGroup get group => FeatureGroup.dailyLife;

  @override
  String get location => '/fashion';

  @override
  bool get showOnDashboard => true;

  @override
  String? subtitle(AppLocalizations l10n) => l10n.subtitleFashion;

  /// ใช้หน้ากล้องเต็มจอ ไม่แสดง CS Orb
  @override
  bool get showOrb => false;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => CapturePage(
        title: (l10n) => l10n.screenFashion,
        resultBuilder: (bytes, image, onRetake, onPickAnother) =>
            FashionResultView(
              bytes: bytes,
              image: image,
              onRetake: onRetake,
              onPickAnother: onPickAnother,
            ),
      ),
    ),
  ];

  @override
  List<CameraChoice> get cameraChoices => const [
    CameraChoice(
      icon: Icons.checkroom_outlined,
      label: _cameraLabel,
      location: '/fashion',
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'match_outfit',
      location: '/fashion',
      keywordsTh: [
        'จับคู่สีเสื้อ',
        'จับคู่สี',
        'สีเสื้อ',
        'แต่งตัว',
        'เสื้อผ้า',
        'ชุด',
        'แฟชั่น',
        'ใส่อะไรดี',
        'เข้ากัน',
      ],
      keywordsEn: [
        'match outfit',
        'outfit',
        'match clothes',
        'fashion',
        'clothes',
        'clothing',
        'what to wear',
        'match colors',
      ],
    ),
  ];
}

String _cameraLabel(AppLocalizations l10n) => l10n.screenFashion;
