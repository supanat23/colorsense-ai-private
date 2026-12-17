import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../orb/cs_orb.dart';
import '../storage/settings_store.dart';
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

/// หน้าที่เปิดได้ระหว่าง onboarding ครั้งแรก (01 → 02 → 03)
const Set<String> onboardingLocations = {
  '/welcome',
  '/screening',
  '/vision-profile',
};

/// เส้นทางที่ต้องไปต่อ: deep link → location ปกติ,
/// ยังไม่ผ่าน onboarding → /welcome
String? resolveRedirect(Uri uri, {required bool onboardingDone}) {
  final deep = deepLinkToLocation(uri);
  final path = deep == null ? uri.path : Uri.parse(deep).path;
  if (!onboardingDone && !onboardingLocations.contains(path)) return '/welcome';
  return deep;
}

/// สร้าง GoRouter จากทุก FeatureModule ใน registry อัตโนมัติ
GoRouter buildAppRouter(
  FeatureRegistry registry, {
  required bool Function() isOnboardingDone,
}) {
  return GoRouter(
    initialLocation: isOnboardingDone() ? '/' : '/welcome',
    routes: [
      // หน้าหลักอยู่ใน ShellRoute เพื่อให้ CS Orb ลอยอยู่มุมขวาล่างทุกหน้า
      ShellRoute(
        builder: (context, state, child) => OrbShell(child: child),
        routes: registry.orbRoutes,
      ),
      ...registry.noOrbRoutes,
    ],
    redirect: (context, state) =>
        resolveRedirect(state.uri, onboardingDone: isOnboardingDone()),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = buildAppRouter(
    ref.watch(featureRegistryProvider),
    isOnboardingDone: () => ref.read(settingsProvider).onboardingDone,
  );
  ref.onDispose(router.dispose);
  return router;
});
