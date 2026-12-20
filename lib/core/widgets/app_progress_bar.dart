import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import '../theme/style_tokens.dart';

/// แถบความคืบหน้า/สัดส่วน (0 ถึง 1)
///
/// ธีมเดิม: [LinearProgressIndicator] สีตาม [color] (หรือสีของธีม)
/// ธีมทดลอง: แท่งไล่สีมุมมนบนแถบ surfaceVariant
/// ค่าตัวเลขต้องแสดงเป็นข้อความคู่กันเสมอ (ไม่สื่อด้วยความยาว/สีอย่างเดียว)
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.minHeight = 8,
    this.color,
    this.semanticsLabel,
    this.semanticsValue,
  });

  final double? value;
  final double minHeight;

  /// สีของแถบในธีมเดิม (null = สีของธีม)
  final Color? color;
  final String? semanticsLabel;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gradient = context.appStyle.accentGradient;
    final v = value;
    if (gradient == null || v == null) {
      return LinearProgressIndicator(
        value: v,
        minHeight: minHeight,
        color: gradient == null ? color : null,
        backgroundColor: t.surfaceVariant,
        semanticsLabel: semanticsLabel,
        semanticsValue: semanticsValue,
      );
    }
    final radius = BorderRadius.circular(minHeight / 2);
    return Semantics(
      label: semanticsLabel,
      value: semanticsValue ?? '${(v.clamp(0.0, 1.0) * 100).round()}%',
      child: Container(
        key: const Key('appProgressBarGradient'),
        height: minHeight,
        decoration: BoxDecoration(
          color: t.surfaceVariant,
          borderRadius: radius,
        ),
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: v.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: gradient, borderRadius: radius),
          ),
        ),
      ),
    );
  }
}
