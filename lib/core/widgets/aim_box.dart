import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';

/// กรอบเล็งสี่เหลี่ยมกลางจอ ขนาดเป็นสัดส่วน [fraction] ของด้านสั้นของจอ
class AimBox extends StatelessWidget {
  const AimBox({super.key, required this.fraction, required this.label});

  final double fraction;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final size = MediaQuery.sizeOf(context).shortestSide * fraction;
    return Semantics(
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          border: Border.all(color: t.surface, width: 4),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: t.textPrimary, width: 2),
          ),
        ),
      ),
    );
  }
}
