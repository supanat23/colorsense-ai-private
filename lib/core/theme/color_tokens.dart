import 'package:material_ui/material_ui.dart';

import 'contrast.dart';

/// ชุดสี 16 token ของ UI ที่ widget ทุกตัวต้องใช้ (ห้าม hardcode สี)
///
/// เรียกใช้ใน widget ด้วย `context.tokens`
@immutable
class ColorTokens extends ThemeExtension<ColorTokens> {
  const ColorTokens({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.button,
    required this.buttonText,
    required this.border,
    required this.focus,
    required this.success,
    required this.warning,
    required this.error,
    required this.disabled,
  });

  /// ชื่อ token ทั้ง 16 ตัว เรียงตามไฟล์ theme_tokens.json
  static const List<String> names = [
    'primary',
    'secondary',
    'accent',
    'background',
    'surface',
    'surfaceVariant',
    'textPrimary',
    'textSecondary',
    'button',
    'buttonText',
    'border',
    'focus',
    'success',
    'warning',
    'error',
    'disabled',
  ];

  /// สร้างจาก JSON ของธีมหนึ่งชุด เช่น `{"primary": {"hex": "#1F5FA8"}, ...}`
  factory ColorTokens.fromJson(Map<String, dynamic> json) {
    Color read(String name) {
      final entry = json[name];
      if (entry is! Map || entry['hex'] is! String) {
        throw FormatException('ไม่พบ token "$name" ในชุดสี');
      }
      return colorFromHex(entry['hex'] as String);
    }

    return ColorTokens.fromMap({for (final n in names) n: read(n)});
  }

  /// สร้างจาก Map ของชื่อ token กับสี (ต้องครบ 16 ตัว)
  factory ColorTokens.fromMap(Map<String, Color> m) {
    Color get(String n) =>
        m[n] ?? (throw ArgumentError('ไม่พบ token "$n"'));
    return ColorTokens(
      primary: get('primary'),
      secondary: get('secondary'),
      accent: get('accent'),
      background: get('background'),
      surface: get('surface'),
      surfaceVariant: get('surfaceVariant'),
      textPrimary: get('textPrimary'),
      textSecondary: get('textSecondary'),
      button: get('button'),
      buttonText: get('buttonText'),
      border: get('border'),
      focus: get('focus'),
      success: get('success'),
      warning: get('warning'),
      error: get('error'),
      disabled: get('disabled'),
    );
  }

  final Color primary;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color button;
  final Color buttonText;
  final Color border;
  final Color focus;
  final Color success;
  final Color warning;
  final Color error;
  final Color disabled;

  /// token ทั้งหมดในรูป Map ชื่อ → สี (ลำดับตาม [names])
  Map<String, Color> toMap() => {
        'primary': primary,
        'secondary': secondary,
        'accent': accent,
        'background': background,
        'surface': surface,
        'surfaceVariant': surfaceVariant,
        'textPrimary': textPrimary,
        'textSecondary': textSecondary,
        'button': button,
        'buttonText': buttonText,
        'border': border,
        'focus': focus,
        'success': success,
        'warning': warning,
        'error': error,
        'disabled': disabled,
      };

  /// HEX ของ token ทั้งหมด ใช้ตรวจ contrast
  Map<String, String> toHexMap() =>
      toMap().map((k, v) => MapEntry(k, colorToHex(v)));

  @override
  ColorTokens copyWith({
    Color? primary,
    Color? secondary,
    Color? accent,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textSecondary,
    Color? button,
    Color? buttonText,
    Color? border,
    Color? focus,
    Color? success,
    Color? warning,
    Color? error,
    Color? disabled,
  }) {
    return ColorTokens(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      button: button ?? this.button,
      buttonText: buttonText ?? this.buttonText,
      border: border ?? this.border,
      focus: focus ?? this.focus,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  ColorTokens lerp(ColorTokens? other, double t) {
    if (other == null) return this;
    final a = toMap();
    final b = other.toMap();
    return ColorTokens.fromMap({
      for (final n in names) n: Color.lerp(a[n], b[n], t)!,
    });
  }

  @override
  bool operator ==(Object other) =>
      other is ColorTokens &&
      names.every((n) => toMap()[n] == other.toMap()[n]);

  @override
  int get hashCode => Object.hashAll(toMap().values);
}

/// ทางลัดอ่าน [ColorTokens] จากธีมปัจจุบัน
extension ColorTokensContext on BuildContext {
  ColorTokens get tokens {
    final t = Theme.of(this).extension<ColorTokens>();
    assert(t != null, 'ThemeData ต้องสร้างด้วย buildAppTheme()');
    return t!;
  }
}
