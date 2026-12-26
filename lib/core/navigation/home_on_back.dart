import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/settings_store.dart';
import '../ui/reveal_page.dart';

/// หน้าที่เปิดเป็นหน้าแรกของแอป (เช่น จาก deep link): ปุ่มย้อนพาไปหน้าหลักก่อน
/// ไม่ออกจากแอปทันที (หน้าหลักจัดการปุ่มย้อนของตัวเอง ดู DashboardPage)
///
/// ระหว่าง onboarding ครั้งแรกยังไม่มีหน้าหลัก ปุ่มย้อนจึงทำงานตามปกติ
class HomeOnBack extends ConsumerWidget {
  const HomeOnBack({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = !ref.watch(
      settingsProvider.select((s) => s.onboardingDone),
    );
    return PopScope(
      canPop: onboarding || (ModalRoute.of(context)?.canPop ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) GoRouter.of(context).go('/');
      },
      child: child,
    );
  }
}

/// ครอบหน้าของ [route] ด้วย [HomeOnBack] (เส้นทางย่อยมีหน้าแม่ให้ย้อนอยู่แล้ว)
///
/// ทุกหน้าในนี้เปิดแบบขยายออกจากปุ่มได้ เมื่อส่ง [RevealOrigin] เป็น `extra`
RouteBase withHomeOnBack(RouteBase route) => _wrap(route, homeOnBack: true);

RouteBase _wrap(RouteBase route, {required bool homeOnBack}) {
  if (route is! GoRoute) return route;
  final builder = route.builder;
  if (builder == null) return route;
  return GoRoute(
    path: route.path,
    name: route.name,
    redirect: route.redirect,
    routes: [for (final r in route.routes) _wrap(r, homeOnBack: false)],
    pageBuilder: (context, state) {
      final page = Builder(builder: (context) => builder(context, state));
      final child = homeOnBack ? HomeOnBack(child: page) : page;
      final name = state.name ?? state.path;
      final origin = state.extra;
      if (origin is RevealOrigin) {
        return revealPage(
          context,
          key: state.pageKey,
          name: name,
          origin: origin,
          child: child,
        );
      }
      // เหมือนหน้าที่ go_router สร้างให้เอง
      return MaterialPage<void>(
        key: state.pageKey,
        name: name,
        arguments: {...state.pathParameters, ...state.uri.queryParameters},
        restorationId: state.pageKey.value,
        child: child,
      );
    },
  );
}
