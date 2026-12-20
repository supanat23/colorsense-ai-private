import 'package:material_ui/material_ui.dart';

import 'contrast.dart';

/// สีไล่ของธีมทดลอง อ่านจากธีม `gradient_<profile>_<light|dark>` ใน theme_tokens.json
/// (แยกตาม Vision Profile และความสว่าง)
///
/// - [accent] ไล่สีสว่าง ใช้กับกราฟิกที่ไม่มีข้อความทับ (วงแหวน แท่งกราฟ
///   ขอบปุ่มรอง แถบสไลเดอร์ CS Orb)
/// - [button] ไล่สีโทนเข้ม ใช้กับพื้นที่มีข้อความ [onGradient] ทับ
///   (ปุ่มหลัก แท็บที่เลือก) ผ่าน 4.5:1 ทุกจุดของ gradient
@immutable
class GradientPalette {
  const GradientPalette({
    required this.accent,
    required this.button,
    required this.onGradient,
    required this.shadow,
  });

  /// ชื่อ key ใน theme_tokens.json (นอกเหนือจาก 16 token)
  static const List<String> accentKeys = [
    'gradientStart',
    'gradientMiddle',
    'gradientEnd',
  ];
  static const List<String> buttonKeys = [
    'buttonGradientStart',
    'buttonGradientMiddle',
    'buttonGradientEnd',
  ];

  /// อ่านจาก JSON ของธีมหนึ่งชุด คืน null ถ้าไม่มีสีไล่ครบ
  static GradientPalette? tryFromJson(Map<String, dynamic> json) {
    Color? read(String name) {
      final entry = json[name];
      if (entry is! Map || entry['hex'] is! String) return null;
      return colorFromHex(entry['hex'] as String);
    }

    final accent = accentKeys.map(read).toList();
    final button = buttonKeys.map(read).toList();
    final on = read('onGradient');
    final shadow = read('shadow');
    if (accent.contains(null) || button.contains(null) || on == null) {
      return null;
    }
    return GradientPalette(
      accent: accent.cast<Color>(),
      button: button.cast<Color>(),
      onGradient: on,
      shadow: shadow ?? on,
    );
  }

  final List<Color> accent;
  final List<Color> button;
  final Color onGradient;
  final Color shadow;
}

/// รูปทรงและลูกเล่นของธีม (มุมโค้ง เงา สีไล่) แนบใน ThemeData คู่กับ ColorTokens
///
/// อ่านใน widget ด้วย `context.appStyle` ธีมเดิมคือ [StyleTokens.classic]
/// ซึ่งไม่มีสีไล่ ([isGradient] = false) และค่าเท่ากับที่ใช้ก่อนมีธีมทดลอง
@immutable
class StyleTokens extends ThemeExtension<StyleTokens> {
  const StyleTokens({
    required this.isGradient,
    required this.cardRadius,
    required this.buttonRadius,
    required this.largeButtonRadius,
    required this.panelRadius,
    required this.largePanelRadius,
    this.accentGradient,
    this.buttonGradient,
    this.onGradient,
    this.cardShadow = const [],
  });

  /// ธีมเดิม (ค่าเดียวกับก่อนมีธีมทดลอง)
  static const StyleTokens classic = StyleTokens(
    isGradient: false,
    cardRadius: 12,
    buttonRadius: 12,
    largeButtonRadius: 16,
    panelRadius: 12,
    largePanelRadius: 16,
  );

  /// ธีมทดลองไล่สี ([p] ตามโปรไฟล์และความสว่าง)
  factory StyleTokens.gradient(GradientPalette p) => StyleTokens(
    isGradient: true,
    cardRadius: 22,
    buttonRadius: 999,
    largeButtonRadius: 24,
    panelRadius: 18,
    largePanelRadius: 24,
    accentGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: p.accent,
    ),
    buttonGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: p.button,
    ),
    onGradient: p.onGradient,
    cardShadow: [
      BoxShadow(
        color: p.shadow.withValues(alpha: 0.35),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ],
  );

  /// เปิดธีมทดลองไล่สีอยู่หรือไม่
  final bool isGradient;
  final double cardRadius;

  /// มุมของปุ่มปกติ (999 = ทรงแคปซูล)
  final double buttonRadius;
  final double largeButtonRadius;

  /// มุมของแผง/แบนเนอร์/กล่องข้อความ
  final double panelRadius;

  /// มุมของแผงใหญ่ เช่น ปุ่มลัดของ CS Orb ส่วนผล AI ออนไลน์
  final double largePanelRadius;

  /// ไล่สีสว่าง สำหรับกราฟิกที่ไม่มีข้อความทับ
  final Gradient? accentGradient;

  /// ไล่สีโทนเข้ม สำหรับพื้นที่มีข้อความ [onGradient]
  final Gradient? buttonGradient;

  /// สีข้อความ/ไอคอนบน [buttonGradient]
  final Color? onGradient;
  final List<BoxShadow> cardShadow;

  @override
  StyleTokens copyWith({
    bool? isGradient,
    double? cardRadius,
    double? buttonRadius,
    double? largeButtonRadius,
    double? panelRadius,
    double? largePanelRadius,
    Gradient? accentGradient,
    Gradient? buttonGradient,
    Color? onGradient,
    List<BoxShadow>? cardShadow,
  }) => StyleTokens(
    isGradient: isGradient ?? this.isGradient,
    cardRadius: cardRadius ?? this.cardRadius,
    buttonRadius: buttonRadius ?? this.buttonRadius,
    largeButtonRadius: largeButtonRadius ?? this.largeButtonRadius,
    panelRadius: panelRadius ?? this.panelRadius,
    largePanelRadius: largePanelRadius ?? this.largePanelRadius,
    accentGradient: accentGradient ?? this.accentGradient,
    buttonGradient: buttonGradient ?? this.buttonGradient,
    onGradient: onGradient ?? this.onGradient,
    cardShadow: cardShadow ?? this.cardShadow,
  );

  /// สลับธีมแบบทันที (ไม่ผสมสีไล่ระหว่างธีม)
  @override
  StyleTokens lerp(StyleTokens? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

/// ทางลัดอ่าน [StyleTokens] จากธีมปัจจุบัน (ไม่มี = ธีมเดิม)
extension StyleTokensContext on BuildContext {
  StyleTokens get appStyle =>
      Theme.of(this).extension<StyleTokens>() ?? StyleTokens.classic;
}
