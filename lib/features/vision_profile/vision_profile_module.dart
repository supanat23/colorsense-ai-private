import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../core/navigation/placeholder_module.dart';
import '../../l10n/app_localizations.dart';

/// Screen 03 เลือก Vision Profile (หน้าชั่วคราว)
class VisionProfileModule extends PlaceholderFeatureModule {
  const VisionProfileModule();

  @override
  String get id => 'vision_profile';

  @override
  String title(AppLocalizations l10n) => l10n.screenVisionProfile;

  @override
  IconData get icon => Icons.visibility_outlined;

  @override
  FeatureGroup get group => FeatureGroup.settings;

  @override
  String get location => '/vision-profile';

  @override
  bool get showOnDashboard => false;
}
