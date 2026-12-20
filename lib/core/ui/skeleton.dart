import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import 'motion.dart';

/// โครงเนื้อหาระหว่างรอผล (แทนวงหมุน) แถบเงาเลื่อนผ่านด้วยสีจากธีม
///
/// ลดการเคลื่อนไหว = แถบนิ่ง ไม่มี animation วนซ้ำ (pumpAndSettle จบได้)
/// ควรวางคู่กับข้อความบอกว่ากำลังโหลด ไม่สื่อสถานะด้วยรูปทรงอย่างเดียว
class SkeletonBlock extends StatefulWidget {
  const SkeletonBlock({
    super.key,
    this.lines = 3,
    this.lineHeight = 14,
    this.leading = false,
  });

  /// จำนวนแถบข้อความ (แถบสุดท้ายสั้นกว่า)
  final int lines;
  final double lineHeight;

  /// มีกล่องสี่เหลี่ยมด้านหน้า (เช่น ช่องสี) หรือไม่
  final bool leading;

  @override
  State<SkeletonBlock> createState() => _SkeletonBlockState();
}

class _SkeletonBlockState extends State<SkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        !Motion.reduced(context) && TickerMode.valuesOf(context).enabled;
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final shift = _controller.value * 3 - 1.5;
          final decoration = BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              begin: Alignment(shift - 1, 0),
              end: Alignment(shift + 1, 0),
              colors: [t.surfaceVariant, t.border, t.surfaceVariant],
              stops: const [0.25, 0.5, 0.75],
            ),
          );
          Widget bar(double widthFactor) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: widthFactor,
            child: Container(height: widget.lineHeight, decoration: decoration),
          );
          return Row(
            key: const Key('skeleton'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.leading) ...[
                Container(width: 48, height: 48, decoration: decoration),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.lines; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      bar(i == widget.lines - 1 && widget.lines > 1 ? 0.6 : 1),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
