import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/settings_store.dart';
import 'color_tokens.dart';
import 'theme_repository.dart';
import 'vision_profile.dart';

/// ชุดสีที่โหลดแล้ว ต้อง override ใน ProviderScope ตอนเริ่มแอป (ดู main.dart)
final themeRepositoryProvider = Provider<ThemeRepository>(
  (ref) => throw UnimplementedError(
    'ต้อง override themeRepositoryProvider ด้วย ThemeRepository ที่โหลดแล้ว',
  ),
);

/// Vision Profile ปัจจุบัน (อ่าน/บันทึกผ่าน settingsProvider)
final visionProfileProvider =
    NotifierProvider<VisionProfileNotifier, VisionProfile>(
  VisionProfileNotifier.new,
);

class VisionProfileNotifier extends Notifier<VisionProfile> {
  @override
  VisionProfile build() =>
      ref.watch(settingsProvider.select((s) => s.visionProfile));

  Future<void> select(VisionProfile profile) =>
      ref.read(settingsProvider.notifier).setVisionProfile(profile);
}

/// โหมด Light/Dark/ตามระบบ (อ่าน/บันทึกผ่าน settingsProvider)
final themeModeProvider = NotifierProvider<ThemeModeNotifier, AppThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => ref.watch(settingsProvider.select((s) => s.themeMode));

  Future<void> select(AppThemeMode mode) =>
      ref.read(settingsProvider.notifier).setThemeMode(mode);
}

/// สีเน้นสำหรับผู้ใช้ Normal Vision
final normalAccentProvider = NotifierProvider<NormalAccentNotifier, NormalAccent>(
  NormalAccentNotifier.new,
);

class NormalAccentNotifier extends Notifier<NormalAccent> {
  @override
  NormalAccent build() => ref.watch(settingsProvider.select((s) => s.accent));

  Future<void> select(NormalAccent accent) =>
      ref.read(settingsProvider.notifier).setAccent(accent);
}

/// ชุดสีของความสว่างที่ระบุ ตามโปรไฟล์และ accent ปัจจุบัน
final colorTokensProvider = Provider.family<ColorTokens, Brightness>(
  (ref, brightness) => ref.watch(themeRepositoryProvider).tokensFor(
        ref.watch(visionProfileProvider),
        brightness,
        accent: ref.watch(normalAccentProvider),
      ),
);

/// ขนาดตัวอักษรของทั้งแอป (1.0 / 1.3 / 1.6)
final fontScaleProvider =
    Provider<double>((ref) => ref.watch(settingsProvider.select((s) => s.fontScale)));

/// แปลง [AppThemeMode] ของเราเป็น [ThemeMode] ของ Flutter
ThemeMode toFlutterThemeMode(AppThemeMode mode) => switch (mode) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    };
