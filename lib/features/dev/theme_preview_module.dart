import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/navigation/feature_module.dart';
import '../../l10n/app_localizations.dart';
import 'theme_preview_page.dart';

/// หน้าทดสอบธีมชั่วคราว (ลบออกเมื่อมีหน้าตั้งค่าจริง)
class ThemePreviewModule extends FeatureModule {
  const ThemePreviewModule();

  @override
  String get id => 'dev_theme_preview';

  @override
  String title(AppLocalizations l10n) => l10n.themePreviewTitle;

  @override
  IconData get icon => Icons.palette_outlined;

  @override
  FeatureGroup get group => FeatureGroup.system;

  @override
  String get location => '/dev/theme';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: '/dev/theme',
      name: id,
      builder: (context, state) => const ThemePreviewPage(),
    ),
  ];

  @override
  bool get showOnDashboard => false;

  /// หน้าสำหรับนักพัฒนา ไม่แสดงในแอปที่ปล่อยจริง
  @override
  bool get showInMenu => !kReleaseMode;
}
