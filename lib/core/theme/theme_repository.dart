import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'color_tokens.dart';
import 'style_tokens.dart';
import 'vision_profile.dart';

/// โหลดชุดสีทั้ง 10 ธีมจาก assets/tokens/theme_tokens.json
/// และธีมทดลองไล่สี (`gradient_dark`) ถ้ามีในไฟล์
class ThemeRepository {
  ThemeRepository(
    Map<String, ColorTokens> themes, {
    this.gradientTokens,
    this.gradientPalette,
  }) : _themes = Map.unmodifiable(themes) {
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
    final gradient = decoded[gradientThemeId] as Map<String, dynamic>?;
    return ThemeRepository(
      {
        for (final e in decoded.entries)
          if (e.key != gradientThemeId)
            e.key: ColorTokens.fromJson(e.value as Map<String, dynamic>),
      },
      gradientTokens: gradient == null ? null : ColorTokens.fromJson(gradient),
      gradientPalette:
          gradient == null ? null : GradientPalette.tryFromJson(gradient),
    );
  }

  /// รหัสธีมทดลองไล่สีในไฟล์ (ไม่นับรวมใน [themeIds])
  static const String gradientThemeId = 'gradient_dark';

  /// ชุดสีพื้นฐานของธีมทดลอง (ยังไม่ปรับสีสถานะตามโปรไฟล์)
  final ColorTokens? gradientTokens;

  /// สีไล่ของธีมทดลอง
  final GradientPalette? gradientPalette;

  /// มีธีมทดลองครบทั้งชุดสีและสีไล่หรือไม่
  bool get hasGradientTheme =>
      gradientTokens != null && gradientPalette != null;

  /// ชุดสีของธีมทดลองสำหรับ [profile]
  ///
  /// พื้น ตัวอักษร และสีเน้นมาจาก `gradient_dark` ส่วนสีสถานะ
  /// (success/warning/error) ใช้ของ `<profile>_dark` เพื่อให้ยังแยกกันได้
  /// ตามภาวะการมองเห็นสีของผู้ใช้ (ตรวจคอนทราสต์ไว้ใน contrast_check.py)
  ColorTokens gradientTokensFor(VisionProfile profile) {
    final base = gradientTokens ??
        (throw StateError('ไม่มีธีม "$gradientThemeId" ในชุดสี'));
    final status = byId(themeId(profile, Brightness.dark));
    return base.copyWith(
      success: status.success,
      warning: status.warning,
      error: status.error,
    );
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
