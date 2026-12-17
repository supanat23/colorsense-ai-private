import 'dart:io';

import 'package:colorsense_ai/core/ai/offline/color_classifier.dart';
import 'package:colorsense_ai/app.dart';
import 'package:colorsense_ai/core/storage/settings_store.dart';
import 'package:colorsense_ai/core/theme/theme_providers.dart';
import 'package:colorsense_ai/core/theme/theme_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// โหลดชุดสีจากไฟล์ asset โดยตรง (ใช้ใน test ที่ไม่มี asset bundle)
/// ตัวจำแนกสีจากไฟล์สีอ้างอิงจริงของแอป
ColorClassifier loadTestClassifier() => ColorClassifier.fromJsonString(
  File(ColorClassifier.assetPath).readAsStringSync(),
);

ThemeRepository loadTestThemes() => ThemeRepository.fromJsonString(
  File(ThemeRepository.assetPath).readAsStringSync(),
);

/// SettingsStore บน shared_preferences จำลอง
///
/// [reset] = false ใช้ค่าที่บันทึกไว้แล้ว (จำลองการปิดแล้วเปิดแอปใหม่)
Future<SettingsStore> makeSettingsStore({
  Map<String, Object> initial = const {},
  bool reset = true,
}) async {
  if (reset) SharedPreferences.setMockInitialValues(initial);
  return SettingsStore(await SharedPreferences.getInstance());
}

/// ProviderContainer พร้อมชุดสีและการตั้งค่าจำลอง
///
/// ค่าเริ่มต้นถือว่าผ่าน onboarding แล้ว ([onboarded]) เพื่อให้เปิดที่ Dashboard
Future<ProviderContainer> makeContainer({
  Map<String, Object> prefs = const {},
  bool resetPrefs = true,
  bool onboarded = true,
  List overrides = const [],
}) async {
  final store = await makeSettingsStore(
    initial: {'settings.onboardingDone': onboarded, ...prefs},
    reset: resetPrefs,
  );
  return ProviderContainer(
    overrides: [
      themeRepositoryProvider.overrideWithValue(loadTestThemes()),
      settingsStoreProvider.overrideWithValue(store),
      colorClassifierProvider.overrideWithValue(loadTestClassifier()),
      ...overrides,
    ],
  );
}

Widget buildApp(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: const ColorSenseApp(),
);
