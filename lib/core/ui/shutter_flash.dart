import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import 'motion.dart';

/// แสงวาบเต็มจอสั้น ๆ เมื่อกดถ่ายภาพ เล่นทุกครั้งที่ [trigger] เปลี่ยน
///
/// ใช้สีที่สว่างกว่าระหว่าง background กับ textPrimary ของธีม
/// (สว่างทั้งธีมสว่างและธีมมืด) ไม่ hardcode สี ลดการเคลื่อนไหว = ไม่วาบ
/// เป็นแค่ภาพบนจอ ไม่แตะพิกเซลของภาพที่ถ่าย
class ShutterFlash extends StatefulWidget {
  const ShutterFlash({super.key, required this.trigger});

  final int trigger;

  @override
  State<ShutterFlash> createState() => _ShutterFlashState();
}

class _ShutterFlashState extends State<ShutterFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.flash,
    value: 1,
  );

  @override
  void didUpdateWidget(ShutterFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger && !Motion.reduced(context)) {
      _controller.forward(from: 0);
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
    final bright =
        t.textPrimary.computeLuminance() > t.background.computeLuminance()
        ? t.textPrimary
        : t.background;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            // ขึ้นเร็วแล้วจางลง: ทึบสุด 0.85 ตอนเริ่ม
            final opacity =
                (1 - Motion.exit.transform(_controller.value)) * 0.85;
            if (opacity <= 0) return const SizedBox.expand();
            return SizedBox.expand(
              key: const Key('shutterFlash'),
              child: ColoredBox(color: bright.withValues(alpha: opacity)),
            );
          },
        ),
      ),
    );
  }
}
