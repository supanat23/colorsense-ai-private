import 'package:colorsense_ai/core/navigation/app_router.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/color_tokens.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:colorsense_ai/features/dashboard/dashboard_page.dart';
import 'package:colorsense_ai/features/screening/presentation/screening_page.dart';
import 'package:colorsense_ai/features/vision_profile/vision_profile_page.dart';
import 'package:colorsense_ai/features/welcome/welcome_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void usePhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2220);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> tapKey(WidgetTester tester, String key, {double delta = 200}) async {
  final f = find.byKey(Key(key));
  // Scrollable ของหน้าบนสุด (หน้าที่ถูก push ทับอยู่ยังอยู่ใน tree)
  final scrollable = find.byType(Scrollable).hitTestable().first;
  await tester.scrollUntilVisible(f, delta, scrollable: scrollable);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  test('redirect: ยังไม่ผ่าน onboarding ไปหน้า welcome ยกเว้นหน้า 01-03', () {
    expect(resolveRedirect(Uri.parse('/'), onboardingDone: false), '/welcome');
    expect(resolveRedirect(Uri.parse('/history'), onboardingDone: false), '/welcome');
    expect(resolveRedirect(Uri.parse('/screening'), onboardingDone: false), isNull);
    expect(resolveRedirect(Uri.parse('/vision-profile'), onboardingDone: false), isNull);
    expect(resolveRedirect(Uri.parse('colorsense://history'), onboardingDone: false),
        '/welcome');
    expect(resolveRedirect(Uri.parse('/history'), onboardingDone: true), isNull);
  });

  testWidgets('ครั้งแรก: 01 → ข้าม → 03 → Dashboard แล้วบันทึก onboardingDone',
      (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(onboarded: false);
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);

    // เลือกภาษาแล้วข้อความเปลี่ยนทันที
    await tapKey(tester, 'languageEnglishButton');
    expect(find.text('Choose your language'), findsOneWidget);
    await tapKey(tester, 'languageThaiButton');
    expect(find.text('เลือกภาษา'), findsOneWidget);
    expect(c.read(settingsProvider).language, 'th');
    await tapKey(tester, 'languageEnglishButton');

    await tapKey(tester, 'welcomeNextButton');
    await tapKey(tester, 'skipScreeningButton');
    expect(find.byType(VisionProfilePage), findsOneWidget);

    await tapKey(tester, 'profileCard_deuteranopia');
    expect(c.read(visionProfileProvider), VisionProfile.deuteranopia);

    await tapKey(tester, 'finishOnboardingButton');
    expect(find.byType(DashboardPage), findsOneWidget);
    final s = c.read(settingsProvider);
    expect(s.onboardingDone, isTrue);
    expect(s.language, 'en');
  });

  testWidgets('ครั้งแรก: ทางทำแบบคัดกรอง 01 → 02 → 03', (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(onboarded: false, prefs: {'settings.language': 'en'});
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();

    await tapKey(tester, 'welcomeNextButton');
    await tapKey(tester, 'doScreeningButton');
    expect(find.textContaining('not a medical diagnosis'), findsOneWidget);
    await tapKey(tester, 'screeningNextButton');
    expect(find.byType(VisionProfilePage), findsOneWidget);
  });

  testWidgets('เปิดแอปครั้งต่อไปหลัง onboarding ไปที่ Dashboard ทันที', (tester) async {
    usePhoneView(tester);
    final first = await makeContainer(onboarded: false);
    await first.read(settingsProvider.notifier).setOnboardingDone(true);
    first.dispose();

    final c = await makeContainer(resetPrefs: false);
    addTearDown(c.dispose);
    await tester.pumpWidget(buildApp(c));
    await tester.pumpAndSettle();
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(WelcomePage), findsNothing);
  });

  testWidgets('เลือกโปรไฟล์ในหน้า 03 แล้ว ColorTokens ของทั้งแอปเปลี่ยนทันที',
      (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(prefs: {'settings.themeMode': 'light'});
    addTearDown(c.dispose);
    final repo = c.read(themeRepositoryProvider);
    await tester.pumpWidget(buildApp(c));
    c.read(appRouterProvider).push('/vision-profile');
    await tester.pumpAndSettle();

    ColorTokens tokens() => tester.element(find.byType(VisionProfilePage)).tokens;
    expect(tokens(), repo.byId('normal_light'));
    expect(find.byKey(const Key('finishOnboardingButton')), findsNothing);

    for (final p in VisionProfile.values.skip(1)) {
      await tapKey(tester, 'profileCard_${p.name}');
      expect(tokens(), repo.byId('${p.name}_light'), reason: p.name);
    }
    await tapKey(tester, 'profileCard_normal', delta: -200);
    expect(tokens(), repo.byId('normal_light'));
  });

  testWidgets('หน้า 03: ตัวอย่างสีชุดเดียว เปลี่ยนตามชุดที่เลือก และไปเล่นเกมหาตัวเลขได้',
      (tester) async {
    usePhoneView(tester);
    final c = await makeContainer(prefs: {'settings.themeMode': 'light'});
    addTearDown(c.dispose);
    final repo = c.read(themeRepositoryProvider);
    await tester.pumpWidget(buildApp(c));
    c.read(appRouterProvider).push('/vision-profile');
    await tester.pumpAndSettle();

    final strip = find.byKey(const Key('swatchStrip'));
    Future<void> showStrip() => tester.scrollUntilVisible(strip, 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
    Color stripColor() =>
        (tester.widget<Container>(strip).decoration! as BoxDecoration).color!;

    await showStrip();
    expect(strip, findsOneWidget);
    expect(stripColor(), repo.byId('normal_light').background);
    await tapKey(tester, 'profileCard_tritanopia', delta: -200);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    await showStrip();
    expect(stripColor(), repo.byId('tritanopia_light').background);

    await tapKey(tester, 'tryScreeningButton');
    expect(find.byType(ScreeningPage), findsOneWidget);
  });

  for (final mode in ['light', 'dark']) {
    testWidgets('หน้า 01 และ 03 ไม่ overflow ที่ fontScale 1.6 ($mode)', (tester) async {
      usePhoneView(tester);
      final c = await makeContainer(onboarded: false, prefs: {
        'settings.fontScale': 1.6,
        'settings.themeMode': mode,
        'settings.language': 'th',
      });
      addTearDown(c.dispose);
      await tester.pumpWidget(buildApp(c));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      await tapKey(tester, 'welcomeNextButton');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await tester.pumpAndSettle();
      await tapKey(tester, 'skipScreeningButton');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -6000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
