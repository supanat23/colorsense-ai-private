import 'package:colorsense_ai/core/ai/ai_mode.dart';
import 'package:colorsense_ai/core/storage/app_settings.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/vision_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ไม่มีค่าที่บันทึกไว้ ได้ค่าเริ่มต้น', () async {
    final store = await makeSettingsStore();
    expect(store.load(), const AppSettings());
  });

  test('บันทึกแล้วอ่านกลับได้ครบทุกค่า', () async {
    final store = await makeSettingsStore();
    const s = AppSettings(
      language: 'en',
      themeMode: AppThemeMode.dark,
      visionProfile: VisionProfile.deuteranopia,
      accent: NormalAccent.teal,
      fontScale: 1.3,
      speechRate: 0.8,
      aiMode: AiMode.auto,
      metricsEnabled: true,
      onboardingDone: true,
    );
    await store.save(s);
    final reopened = await makeSettingsStore(reset: false);
    expect(reopened.load(), s);
  });

  test('ค่าที่ผิดรูปแบบใช้ค่าเริ่มต้นแทน', () async {
    final store = await makeSettingsStore(initial: {
      'settings.language': 'fr',
      'settings.visionProfile': 'unknown',
      'settings.fontScale': 2.5,
      'settings.speechRate': 9.0,
    });
    final s = store.load();
    expect(s.language, isNull);
    expect(s.visionProfile, VisionProfile.normal);
    expect(s.fontScale, 1.0);
    expect(s.speechRate, 1.0);
  });

  test('เปลี่ยนค่าผ่าน providers แล้ว "เปิดแอปใหม่" ค่ายังอยู่', () async {
    final first = await makeContainer();
    await first.read(visionProfileProvider.notifier).select(VisionProfile.monochromacy);
    await first.read(themeModeProvider.notifier).select(AppThemeMode.dark);
    await first.read(normalAccentProvider.notifier).select(NormalAccent.blue);
    await first.read(settingsProvider.notifier).setLanguage('th');
    await first.read(settingsProvider.notifier).setFontScale(1.6);
    await first.read(settingsProvider.notifier).setOnboardingDone(true);
    first.dispose();

    final second = await makeContainer(resetPrefs: false);
    addTearDown(second.dispose);
    expect(second.read(visionProfileProvider), VisionProfile.monochromacy);
    expect(second.read(themeModeProvider), AppThemeMode.dark);
    expect(second.read(normalAccentProvider), NormalAccent.blue);
    expect(second.read(fontScaleProvider), 1.6);
    final s = second.read(settingsProvider);
    expect(s.language, 'th');
    expect(s.onboardingDone, isTrue);
  });

  test('ตั้งภาษากลับเป็นตามเครื่องได้', () async {
    final c = await makeContainer(prefs: {'settings.language': 'en'});
    addTearDown(c.dispose);
    await c.read(settingsProvider.notifier).setLanguage(null);
    final reopened = await makeSettingsStore(reset: false);
    expect(reopened.load().language, isNull);
  });
}
