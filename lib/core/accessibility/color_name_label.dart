import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../ai/offline/color_classifier.dart';
import 'colorsym_symbol.dart';

/// ชื่อสีพร้อมสัญลักษณ์ ColorSym คู่กันเสมอ (CLAUDE.md กฎข้อ 3)
///
/// ทุกที่ที่แสดงชื่อสีต้องใช้ widget นี้ ห้ามแสดงชื่อสีด้วย Text ตรง ๆ
class ColorNameLabel extends StatelessWidget {
  /// ชื่อสีของผลจับคู่ ถ้าความมั่นใจต่ำจะแสดงว่า "ใกล้เคียง <ชื่อ>"
  ColorNameLabel.match(
    ColorMatch match, {
    super.key,
    this.style,
    this.symbolSize,
    this.textKey,
  }) : reference = match.reference,
       approximate = match.isApproximate;

  /// ชื่อของสีอ้างอิงหนึ่งสี
  const ColorNameLabel.reference(
    this.reference, {
    super.key,
    this.style,
    this.symbolSize,
    this.textKey,
    this.approximate = false,
  });

  final ColorReference reference;
  final bool approximate;
  final TextStyle? style;

  /// ขนาดสัญลักษณ์ ค่าเริ่มต้นคือ 1.8 เท่าของขนาดตัวอักษร
  final double? symbolSize;

  /// key ของข้อความชื่อสี (ใช้ในเทสต์)
  final Key? textKey;

  /// ชื่อที่แสดงตามภาษาปัจจุบัน
  static String nameOf(
    AppLocalizations l10n,
    ColorReference reference, {
    bool approximate = false,
  }) {
    final name = reference.nameFor(l10n.localeName);
    return approximate ? l10n.resultNearName(name) : name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final effective = DefaultTextStyle.of(context).style.merge(style);
    final textScaler = MediaQuery.textScalerOf(context);
    final size =
        symbolSize ?? textScaler.scale((effective.fontSize ?? 14) * 1.8);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColorSymSymbol(code: reference.colorSymCode, size: size),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            nameOf(l10n, reference, approximate: approximate),
            key: textKey,
            style: style,
          ),
        ),
      ],
    );
  }
}
