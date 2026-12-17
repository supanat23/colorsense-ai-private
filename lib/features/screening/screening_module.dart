import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'screening_placeholder_page.dart';

/// Screen 02 คัดกรองสายตาเบื้องต้น (ยังเป็นหน้าชั่วคราว ทำจริงใน Phase 9)
class ScreeningModule extends FeatureModule {
  const ScreeningModule();

  @override
  String get id => 'screening';

  @override
  String title(AppLocalizations l10n) => l10n.screenScreening;

  @override
  IconData get icon => Icons.remove_red_eye_outlined;

  @override
  FeatureGroup get group => FeatureGroup.learning;

  @override
  String get location => '/screening';

  @override
  List<RouteBase> get routes => [
        GoRoute(
          path: location,
          name: id,
          builder: (context, state) => const ScreeningPlaceholderPage(),
        ),
      ];

  @override
  bool get showOnDashboard => false;
}
