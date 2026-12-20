import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'color_tokens.dart';
import 'style_tokens.dart';
import 'vision_profile.dart';

/// โหลดชุดสีทั้ง 10 ธีมจาก assets/tokens/theme_tokens.json
/// และธีมทดลองไล่สี 10 ชุด (`gradient_<profile>_<light|dark>`) ถ้ามีในไฟล์
class ThemeRepository {
  ThemeRepository(
    Map<String, ColorTokens> themes, {
    Map<String, ColorTokens> gradientThemes = const {},
    Map<String, GradientPalette> gradientPalettes = const {},
  }) : _themes = Map.unmodifiable(themes),
       _gradientThemes = Map.unmodifiable(gradientThemes),
       _gradientPalettes = Map.unmodifiable(gradientPalettes) {
    for (final p in VisionProfile.values) {
      for (final b in Brightness.values) {
        final id = themeId(p, b);
        if (!_themes.containsKey(id)) {
          throw FormatException('ชุดสีไม่มีธีม "$id"');
        }
      }
    }
  }

  /// แปลงเนื้อหา JSON ทั้งไฟล์
  factory ThemeRepository.fromJsonString(String source) {
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final themes = <String, ColorTokens>{};
    final gradientThemes = <String, ColorTokens>{};
    final gradientPalettes = <String, GradientPalette>{};
    for (final e in decoded.entries) {
      final json = e.value as Map<String, dynamic>;
      if (!e.key.startsWith(gradientPrefix)) {
        themes[e.key] = ColorTokens.fromJson(json);
        continue;
      }
      final palette = GradientPalette.tryFromJson(json);
      if (palette == null) continue;
      gradientThemes[e.key] = ColorTokens.fromJson(json);
      gradientPalettes[e.key] = palette;
    }
    return ThemeRepository(
      themes,
      gradientThemes: gradientThemes,
      gradientPalettes: gradientPalettes,
    );
  }

  /// คำนำหน้ารหัสธีมทดลองไล่สีในไฟล์ (ไม่นับรวมใน [themeIds])
  static const String gradientPrefix = 'gradient_';

  /// รหัสธีมทดลองไล่สี เช่น `gradient_protanopia_dark`
  static String gradientThemeId(VisionProfile profile, Brightness brightness) =>
      '$gradientPrefix${themeId(profile, brightness)}';

  final Map<String, ColorTokens> _gradientThemes;
  final Map<String, GradientPalette> _gradientPalettes;

  /// รหัสธีมทดลองทั้งหมดที่มีในไฟล์
  Iterable<String> get gradientThemeIds => _gradientThemes.keys;

  /// มีธีมทดลองครบทุก Vision Profile x สว่าง/มืดหรือไม่
  bool get hasGradientTheme => [
    for (final p in VisionProfile.values)
      for (final b in Brightness.values) gradientThemeId(p, b),
  ].every(_gradientPalettes.containsKey);

  /// ชุดสีของธีมทดลองสำหรับ [profile] และ [brightness]
  ///
  /// สีหลัก (พื้น ปุ่ม สีเน้น) ออกแบบแยกตามโปรไฟล์ให้ยังแยกกันได้หลังจำลอง
  /// ภาวะตาบอดสี ส่วนสีสถานะ (success/warning/error) เท่ากับธีมเดิมของ
  /// `<profile>_<light|dark>` (ตรวจคอนทราสต์ไว้ใน contrast_check.py)
  ColorTokens gradientTokensFor(VisionProfile profile, Brightness brightness) {
    final id = gradientThemeId(profile, brightness);
    return _gradientThemes[id] ?? (throw StateError('ไม่มีธีม "$id" ในชุดสี'));
  }

  /// สีไล่ของธีมทดลองสำหรับ [profile] และ [brightness]
  GradientPalette gradientPaletteFor(
    VisionProfile profile,
    Brightness brightness,
  ) {
    final id = gradientThemeId(profile, brightness);
    return _gradientPalettes[id] ??
        (throw StateError('ไม่มีสีไล่ของธีม "$id" ในชุดสี'));
  }

  static const String assetPath = 'assets/tokens/theme_tokens.json';

  /// โหลดจาก asset bundle ของแอป
  static Future<ThemeRepository> load(AssetBundle bundle) async =>
      ThemeRepository.fromJsonString(await bundle.loadString(assetPath));

  final Map<String, ColorTokens> _themes;

  /// รหัสธีม เช่น `protanopia_dark`
  static String themeId(VisionProfile profile, Brightness brightness) =>
      '${profile.name}_${brightness == Brightness.dark ? 'dark' : 'light'}';

  /// รหัสธีมทั้งหมดที่มีในไฟล์
  Iterable<String> get themeIds => _themes.keys;

  /// ชุดสีตามรหัสธีม
  ColorTokens byId(String id) =>
      _themes[id] ?? (throw ArgumentError('ไม่พบธีม "$id"'));

  /// ชุดสีของ (VisionProfile, Brightness)
  ///
  /// [accent] มีผลเฉพาะโปรไฟล์ normal และใช้สีที่อยู่ในชุด normal
  /// ของความสว่างเดียวกันเท่านั้น เพื่อให้ผ่านเกณฑ์ contrast เสมอ
  ColorTokens tokensFor(
    VisionProfile profile,
    Brightness brightness, {
    NormalAccent accent = NormalAccent.purple,
  }) {
    final base = byId(themeId(profile, brightness));
    if (profile != VisionProfile.normal) return base;
    return switch (accent) {
      NormalAccent.purple => base,
      NormalAccent.blue => base.copyWith(accent: base.primary),
      NormalAccent.teal => base.copyWith(accent: base.secondary),
    };
  }
}
