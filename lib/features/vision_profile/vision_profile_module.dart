import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'vision_profile_page.dart';

/// Screen 03 เลือก Vision Profile
class VisionProfileModule extends FeatureModule {
  const VisionProfileModule();

  @override
  String get id => 'vision_profile';

  @override
  String title(AppLocalizations l10n) => l10n.screenVisionProfile;

  @override
  String? chatGuide(AppLocalizations l10n) => l10n.chatGuideVision;

  @override
  IconData get icon => Icons.visibility_outlined;

  @override
  FeatureGroup get group => FeatureGroup.vision;

  @override
  String get location => '/vision-profile';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: location,
      name: id,
      builder: (context, state) => const VisionProfilePage(),
    ),
  ];

  @override
  bool get showOnDashboard => true;
}
