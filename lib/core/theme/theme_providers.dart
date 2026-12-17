import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'color_tokens.dart';
import 'theme_repository.dart';
import 'vision_profile.dart';

/// ชุดสีที่โหลดแล้ว ต้อง override ใน ProviderScope ตอนเริ่มแอป (ดู main.dart)
final themeRepositoryProvider = Provider<ThemeRepository>(
  (ref) => throw UnimplementedError(
    'ต้อง override themeRepositoryProvider ด้วย ThemeRepository ที่โหลดแล้ว',
  ),
);

/// Vision Profile ปัจจุบัน (ยังไม่บันทึกลงเครื่อง ทำใน Phase 2)
final visionProfileProvider =
    NotifierProvider<VisionProfileNotifier, VisionProfile>(
  VisionProfileNotifier.new,
);

class VisionProfileNotifier extends Notifier<VisionProfile> {
  @override
  VisionProfile build() => VisionProfile.normal;

  void select(VisionProfile profile) => state = profile;
}

/// โหมด Light/Dark/ตามระบบ (ยังไม่บันทึกลงเครื่อง ทำใน Phase 2)
final themeModeProvider = NotifierProvider<ThemeModeNotifier, AppThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.system;

  void select(AppThemeMode mode) => state = mode;
}

/// สีเน้นสำหรับผู้ใช้ Normal Vision
final normalAccentProvider = NotifierProvider<NormalAccentNotifier, NormalAccent>(
  NormalAccentNotifier.new,
);

class NormalAccentNotifier extends Notifier<NormalAccent> {
  @override
  NormalAccent build() => NormalAccent.purple;

  void select(NormalAccent accent) => state = accent;
}

/// ชุดสีของความสว่างที่ระบุ ตามโปรไฟล์และ accent ปัจจุบัน
final colorTokensProvider = Provider.family<ColorTokens, Brightness>(
  (ref, brightness) => ref.watch(themeRepositoryProvider).tokensFor(
        ref.watch(visionProfileProvider),
        brightness,
        accent: ref.watch(normalAccentProvider),
      ),
);

/// แปลง [AppThemeMode] ของเราเป็น [ThemeMode] ของ Flutter
ThemeMode toFlutterThemeMode(AppThemeMode mode) => switch (mode) {
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
    };
