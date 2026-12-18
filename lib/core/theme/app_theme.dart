import 'package:material_ui/material_ui.dart';

import 'color_tokens.dart';
import 'contrast.dart';

/// ฟอนต์หลักของแอป (ฝังในแอป ใช้ได้โดยไม่ต้องมีเน็ต ใบอนุญาต SIL OFL 1.1)
/// Noto Sans สำหรับตัวอักษรละติน และ Noto Sans Thai สำหรับภาษาไทย
/// ไฟล์อยู่ใน assets/fonts/ ประกาศใน pubspec.yaml
const String appFontFamily = 'NotoSans';
const List<String> appFontFallback = ['NotoSansThai'];

/// สร้าง ThemeData (Material 3) จาก [ColorTokens]
///
/// สีทุกตัวมาจาก token เท่านั้น และแนบ [ColorTokens] เป็น extension
/// ให้ widget อ่านผ่าน `context.tokens`
ThemeData buildAppTheme(ColorTokens t, {double fontScale = 1.0}) {
  final brightness = relativeLuminance(colorToHex(t.background)) < 0.5
      ? Brightness.dark
      : Brightness.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: t.primary,
    onPrimary: t.buttonText,
    primaryContainer: t.button,
    onPrimaryContainer: t.buttonText,
    secondary: t.secondary,
    onSecondary: t.background,
    tertiary: t.accent,
    onTertiary: t.background,
    error: t.error,
    onError: t.background,
    surface: t.surface,
    onSurface: t.textPrimary,
    onSurfaceVariant: t.textSecondary,
    surfaceContainerLowest: t.surface,
    surfaceContainerLow: t.surface,
    surfaceContainer: t.surface,
    surfaceContainerHigh: t.surfaceVariant,
    surfaceContainerHighest: t.surfaceVariant,
    outline: t.border,
    outlineVariant: t.border,
    shadow: t.textPrimary,
    scrim: t.textPrimary,
    inverseSurface: t.textPrimary,
    onInverseSurface: t.surface,
    inversePrimary: t.background,
    surfaceTint: t.surface,
  );

  final disabledStyle = ButtonStyle(
    side: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.disabled)
          ? BorderSide(color: t.disabled, width: 1.5)
          : null,
    ),
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    canvasColor: t.background,
    cardColor: t.surface,
    dividerColor: t.border,
    disabledColor: t.disabled,
    focusColor: t.focus.withValues(alpha: 0.24),
    extensions: [t],
    appBarTheme: AppBarTheme(
      backgroundColor: t.background,
      foregroundColor: t.textPrimary,
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      surfaceTintColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: t.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.button,
        foregroundColor: t.buttonText,
        disabledBackgroundColor: t.surface,
        disabledForegroundColor: t.disabled,
        minimumSize: const Size(48, 48),
      ).merge(disabledStyle),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: t.primary,
        side: BorderSide(color: t.border),
        disabledForegroundColor: t.disabled,
        minimumSize: const Size(48, 48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.primary,
        disabledForegroundColor: t.disabled,
        minimumSize: const Size(48, 48),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.buttonText : t.border,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.button : t.surfaceVariant,
      ),
      trackOutlineColor: WidgetStatePropertyAll(t.border),
    ),
    iconTheme: IconThemeData(color: t.textPrimary),
  );

  // ThemeData ยังไม่มีขนาดตัวอักษร (ใส่ภายหลังตาม locale) จึงรวม geometry
  // ของ Material 3 เข้าไปก่อน เพื่อให้ fontScale คูณขนาดได้จริง
  final sized = Typography.material2021().englishLike.merge(base.textTheme);
  return base.copyWith(
    textTheme: sized.apply(
      fontFamily: appFontFamily,
      fontFamilyFallback: appFontFallback,
      fontSizeFactor: fontScale,
      bodyColor: t.textPrimary,
      displayColor: t.textPrimary,
    ),
  );
}
