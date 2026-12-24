import 'package:material_ui/material_ui.dart';

import 'color_tokens.dart';
import 'contrast.dart';
import 'gradient_shapes.dart';
import 'style_tokens.dart';

/// ฟอนต์หลักของแอป (ฝังในแอป ใช้ได้โดยไม่ต้องมีเน็ต ใบอนุญาต SIL OFL 1.1)
/// Noto Sans สำหรับตัวอักษรละติน และ Noto Sans Thai สำหรับภาษาไทย
/// ไฟล์อยู่ใน assets/fonts/ ประกาศใน pubspec.yaml
const String appFontFamily = 'NotoSans';
const List<String> appFontFallback = ['NotoSansThai'];

/// สร้าง ThemeData (Material 3) จาก [ColorTokens]
///
/// สีทุกตัวมาจาก token เท่านั้น และแนบ [ColorTokens] เป็น extension
/// ให้ widget อ่านผ่าน `context.tokens`
///
/// [style] คือรูปทรง/สีไล่ของธีม ([StyleTokens.classic] = ธีมเดิม) แนบเป็น
/// extension ให้อ่านผ่าน `context.appStyle`
ThemeData buildAppTheme(
  ColorTokens t, {
  double fontScale = 1.0,
  StyleTokens style = StyleTokens.classic,
}) {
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
    extensions: [t, style],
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
    // ตัวเลือกที่เลือกอยู่ใช้สีเดียวกับปุ่มหลักทั้งแอป (คู่สี button/buttonText)
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        side: WidgetStatePropertyAll(BorderSide(color: t.border)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? t.button : t.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? t.disabled
              : s.contains(WidgetState.selected)
              ? t.buttonText
              : t.textPrimary,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? t.buttonText : t.textPrimary,
        ),
      ),
    ),
    iconTheme: IconThemeData(color: t.textPrimary),
  );

  // ThemeData ยังไม่มีขนาดตัวอักษร (ใส่ภายหลังตาม locale) จึงรวม geometry
  // ของ Material 3 เข้าไปก่อน เพื่อให้ fontScale คูณขนาดได้จริง
  final sized = Typography.material2021().englishLike.merge(base.textTheme);
  final themed = base.copyWith(
    textTheme: sized.apply(
      fontFamily: appFontFamily,
      fontFamilyFallback: appFontFallback,
      fontSizeFactor: fontScale,
      bodyColor: t.textPrimary,
      displayColor: t.textPrimary,
    ),
    // แถบหัวข้อหน้าหลัก: หัวข้อที่เลือกมีแถบสี ไอคอนทึบ และตัวหนา
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: t.surface.withAlpha(0),
      indicatorColor: t.button,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 26,
          color: states.contains(WidgetState.selected)
              ? t.buttonText
              : t.textPrimary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 13 * fontScale,
          fontFamily: appFontFamily,
          fontFamilyFallback: appFontFallback,
          color: t.textPrimary,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w400,
        ),
      ),
    ),
  );
  final text = themed.textTheme;
  final classic = themed.copyWith(
    appBarTheme: themed.appBarTheme.copyWith(
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    chipTheme: themed.chipTheme.copyWith(
      backgroundColor: t.surface,
      selectedColor: t.button,
      checkmarkColor: t.buttonText,
      side: BorderSide(color: t.border),
      labelStyle: (text.labelLarge ?? const TextStyle()).copyWith(
        color: WidgetStateColor.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? t.buttonText : t.textPrimary,
        ),
      ),
    ),
  );
  return style.isGradient ? _applyGradientStyle(themed, t, style) : classic;
}

/// ส่วนที่ต่างไปของธีมทดลองไล่สี: มุมโค้งใหญ่ เงานุ่ม ปุ่ม/แท็บไล่สี
/// ตัวอักษรหัวข้อหนาขึ้น สีทุกตัวยังมาจาก token เท่านั้น
ThemeData _applyGradientStyle(ThemeData base, ColorTokens t, StyleTokens s) {
  final onGradient = s.onGradient ?? t.buttonText;
  final buttonGradient = s.buttonGradient!;
  final accentGradient = s.accentGradient!;
  final pill = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(s.buttonRadius),
  );
  final shadow = s.cardShadow.isEmpty ? t.background : s.cardShadow.first.color;

  bool selected(Set<WidgetState> st) => st.contains(WidgetState.selected);
  bool disabled(Set<WidgetState> st) => st.contains(WidgetState.disabled);

  Widget gradientFill(
    Set<WidgetState> st,
    Widget? child, {
    bool always = true,
  }) {
    if (disabled(st) || (!always && !selected(st))) return child!;
    return DecoratedBox(
      decoration: ShapeDecoration(gradient: buttonGradient, shape: pill),
      child: child,
    );
  }

  Widget gradientOutline(Set<WidgetState> st, Widget? child) {
    if (disabled(st)) return child!;
    return CustomPaint(
      painter: GradientOutlinePainter(
        gradient: accentGradient,
        radius: s.buttonRadius,
      ),
      child: child,
    );
  }

  final text = base.textTheme;
  TextStyle? bold(TextStyle? x, FontWeight w) =>
      x?.copyWith(fontWeight: w, letterSpacing: 0.1);

  return base.copyWith(
    textTheme: text.copyWith(
      displaySmall: bold(text.displaySmall, FontWeight.w700),
      headlineLarge: bold(text.headlineLarge, FontWeight.w700),
      headlineMedium: bold(text.headlineMedium, FontWeight.w700),
      headlineSmall: bold(text.headlineSmall, FontWeight.w700),
      titleLarge: bold(text.titleLarge, FontWeight.w700),
      titleMedium: bold(text.titleMedium, FontWeight.w600),
      titleSmall: bold(text.titleSmall, FontWeight.w600),
      labelLarge: bold(text.labelLarge, FontWeight.w600),
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: t.background,
      foregroundColor: t.textPrimary,
      surfaceTintColor: t.background,
      titleTextStyle: bold(text.titleLarge, FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      surfaceTintColor: t.surface,
      shadowColor: shadow,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.cardRadius),
        side: BorderSide(color: t.surfaceVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: base.filledButtonTheme.style?.copyWith(
        shape: WidgetStatePropertyAll(pill),
        foregroundColor: WidgetStateProperty.resolveWith(
          (st) => disabled(st) ? t.disabled : onGradient,
        ),
        backgroundBuilder: (context, st, child) => gradientFill(st, child),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: base.outlinedButtonTheme.style?.copyWith(
        shape: WidgetStatePropertyAll(pill),
        foregroundColor: WidgetStateProperty.resolveWith(
          (st) => disabled(st) ? t.disabled : t.textPrimary,
        ),
        side: WidgetStateProperty.resolveWith(
          (st) => disabled(st)
              ? BorderSide(color: t.disabled, width: 1.5)
              : BorderSide.none,
        ),
        backgroundBuilder: (context, st, child) => gradientOutline(st, child),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: base.textButtonTheme.style?.copyWith(
        shape: WidgetStatePropertyAll(pill),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        shape: WidgetStatePropertyAll(pill),
        side: WidgetStatePropertyAll(BorderSide(color: t.border)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (st) => selected(st) ? t.button : t.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (st) => disabled(st)
              ? t.disabled
              : selected(st)
              ? onGradient
              : t.textPrimary,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (st) => selected(st) ? onGradient : t.textPrimary,
        ),
        backgroundBuilder: (context, st, child) =>
            gradientFill(st, child, always: false),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: StadiumBorder(side: BorderSide(color: t.border)),
      side: BorderSide(color: t.border),
      color: WidgetStateProperty.resolveWith(
        (st) => selected(st) ? t.button : t.surface,
      ),
      backgroundColor: t.surface,
      selectedColor: t.button,
      checkmarkColor: onGradient,
      labelStyle: (text.labelLarge ?? const TextStyle()).copyWith(
        color: WidgetStateColor.resolveWith(
          (st) => selected(st) ? onGradient : t.textPrimary,
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (st) => selected(st) ? onGradient : t.border,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (st) => selected(st) ? t.accent : t.surfaceVariant,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (st) => selected(st) ? t.accent : t.border,
      ),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      trackShape: GradientSliderTrackShape(accentGradient),
      activeTrackColor: t.accent,
      inactiveTrackColor: t.surfaceVariant,
      thumbColor: onGradient,
      overlayColor: t.accent.withValues(alpha: 0.2),
      valueIndicatorColor: t.button,
      valueIndicatorTextStyle: text.labelLarge?.copyWith(color: onGradient),
      activeTickMarkColor: onGradient,
      inactiveTickMarkColor: t.border,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: t.accent,
      linearTrackColor: t.surfaceVariant,
      circularTrackColor: t.surfaceVariant,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.cardRadius + 4),
        side: BorderSide(color: t.surfaceVariant),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(s.cardRadius + 4),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s.panelRadius),
        borderSide: BorderSide(color: t.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s.panelRadius),
        borderSide: BorderSide(color: t.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(s.panelRadius),
        borderSide: BorderSide(color: t.focus, width: 2),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: t.textPrimary,
      textColor: t.textPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.panelRadius),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.surfaceVariant,
      contentTextStyle: text.bodyMedium?.copyWith(color: t.textPrimary),
      actionTextColor: t.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.panelRadius),
      ),
    ),
  );
}
