import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'feature_registry.dart';

/// scheme ของ deep link ภายในแอป เช่น `colorsense://analyze`
const String deepLinkScheme = 'colorsense';

/// แปลง deep link `colorsense://history?x=1` เป็น location `/history?x=1`
///
/// คืน null ถ้าไม่ใช่ deep link ของแอป (ให้ router ทำงานตามปกติ)
String? deepLinkToLocation(Uri uri) {
  if (uri.scheme != deepLinkScheme) return null;
  final segments = [
    if (uri.host.isNotEmpty) uri.host,
    ...uri.pathSegments.where((s) => s.isNotEmpty),
  ];
  return Uri(
    path: '/${segments.join('/')}',
    query: uri.hasQuery ? uri.query : null,
  ).toString();
}

/// สร้าง GoRouter จากทุก FeatureModule ใน registry อัตโนมัติ
GoRouter buildAppRouter(FeatureRegistry registry, {String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: registry.routes,
    redirect: (context, state) => deepLinkToLocation(state.uri),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = buildAppRouter(ref.watch(featureRegistryProvider));
  ref.onDispose(router.dispose);
  return router;
});
