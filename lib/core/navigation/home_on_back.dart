import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/settings_store.dart';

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
RouteBase withHomeOnBack(RouteBase route) {
  if (route is! GoRoute) return route;
  final builder = route.builder;
  if (builder == null) return route;
  return GoRoute(
    path: route.path,
    name: route.name,
    redirect: route.redirect,
    routes: route.routes,
    builder: (context, state) => HomeOnBack(child: builder(context, state)),
  );
}
