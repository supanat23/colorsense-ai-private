import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// ย่อ [child] ลงเล็กน้อยขณะนิ้วกดค้าง แล้วคืนขนาดเมื่อปล่อย
///
/// ไม่รับการแตะเอง (ใช้ [Listener]) ปุ่มข้างในยังทำงานตามปกติ
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.pressedScale = 0.92,
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  void didUpdateWidget(PressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1,
        duration: Motion.of(context, Motion.fast),
        curve: Motion.enter,
        child: widget.child,
      ),
    );
  }
}
