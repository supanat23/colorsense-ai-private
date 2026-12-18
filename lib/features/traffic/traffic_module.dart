import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/widgets/aim_box.dart';
import '../../l10n/app_localizations.dart';
import '../smart_analysis/presentation/capture_page.dart';
import 'application/traffic_signal_classifier.dart';
import 'presentation/traffic_banner.dart';
import 'presentation/traffic_result_view.dart';

/// Screen 08 ผู้ช่วยสัญญาณไฟจราจร (รุ่นแรกออฟไลน์ ผู้ใช้เล็งเป้าเอง)
class TrafficModule extends FeatureModule {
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

  /// หน้ากล้องเต็มจอ ไม่แสดง CS Orb
  @override
  bool get showOrb => false;

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => CapturePage(
        title: (l10n) => l10n.screenTraffic,
        hint: (l10n) => l10n.trafficHint,
        aim: (context) => AimBox(
          key: const Key('trafficAimBox'),
          fraction: TrafficSignalClassifier.aimFraction,
          label: AppLocalizations.of(context).trafficAim,
        ),
        banner: const TrafficSafetyBanner(),
        resultBuilder: (bytes, image, onRetake, onPickAnother) =>
            TrafficResultView(
              bytes: bytes,
              image: image,
              onRetake: onRetake,
              onPickAnother: onPickAnother,
            ),
      ),
    ),
  ];

  @override
  List<OrbCommand> get orbCommands => const [
    OrbCommand(
      id: 'traffic_light',
      location: '/traffic',
      keywordsTh: ['สัญญาณไฟ', 'ไฟจราจร', 'ไฟแดง', 'ข้ามถนน'],
      keywordsEn: ['traffic light', 'traffic signal', 'crossing', 'traffic'],
    ),
  ];
}
