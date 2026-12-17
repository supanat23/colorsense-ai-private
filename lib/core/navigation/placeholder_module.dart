import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/placeholder_screen.dart';
import 'feature_module.dart';

/// FeatureModule ที่ยังเป็นหน้าชั่วคราว: route เดียวไปยัง [PlaceholderScreen]
///
/// เมื่อทำหน้าจริงแล้วให้เปลี่ยนไป extend [FeatureModule] ตรง ๆ
abstract class PlaceholderFeatureModule extends FeatureModule {
  const PlaceholderFeatureModule();

  /// ข้อความเตือนที่ต้องแสดงเสมอ (ถ้ามี)
  String? disclaimer(AppLocalizations l10n) => null;

  @override
  List<RouteBase> get routes => [
        GoRoute(
          path: location,
          name: id,
          builder: (context, state) =>
              PlaceholderScreen(title: title, disclaimer: disclaimer),
        ),
      ];
}
