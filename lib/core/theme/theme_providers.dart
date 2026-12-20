import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/settings_store.dart';
import 'color_tokens.dart';
import 'style_tokens.dart';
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

/// ธีมทดลองไล่สีเข้มเปิดอยู่หรือไม่ (เปิดได้เมื่อชุดสีมีธีม gradient_dark)
final gradientThemeProvider = NotifierProvider<GradientThemeNotifier, bool>(
  GradientThemeNotifier.new,
);

class GradientThemeNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(settingsProvider.select((s) => s.gradientTheme)) &&
      ref.watch(themeRepositoryProvider).hasGradientTheme;

  Future<void> set(bool enabled) =>
      ref.read(settingsProvider.notifier).setGradientTheme(enabled);
}

/// ชุดสีของความสว่างที่ระบุ ตามโปรไฟล์และ accent ปัจจุบัน
///
/// เมื่อเปิดธีมทดลอง ทุกความสว่างใช้ชุดสีของธีมทดลอง (โหมดมืด)
final colorTokensProvider = Provider.family<ColorTokens, Brightness>(
  (ref, brightness) {
    final repo = ref.watch(themeRepositoryProvider);
    final profile = ref.watch(visionProfileProvider);
    if (ref.watch(gradientThemeProvider)) {
      return repo.gradientTokensFor(profile);
    }
    return repo.tokensFor(
      profile,
      brightness,
      accent: ref.watch(normalAccentProvider),
    );
  },
);

/// รูปทรง/สีไล่ของธีมปัจจุบัน
final styleTokensProvider = Provider<StyleTokens>((ref) {
  final palette = ref.watch(themeRepositoryProvider).gradientPalette;
  return ref.watch(gradientThemeProvider) && palette != null
      ? StyleTokens.gradient(palette)
      : StyleTokens.classic;
});

/// โหมดของ MaterialApp: ธีมทดลองเป็นโหมดมืดเสมอ
final effectiveThemeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(gradientThemeProvider)
      ? ThemeMode.dark
      : toFlutterThemeMode(ref.watch(themeModeProvider)),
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
