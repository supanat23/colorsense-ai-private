import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// แสดง [child] ด้วยการเลื่อนเข้า + ค่อย ๆ ชัดขึ้น ครั้งเดียวตอนสร้าง
///
/// [offset] เป็นสัดส่วนของขนาด child: (0, 0.15) = เลื่อนขึ้นจากด้านล่าง,
/// (0, -0.3) = เลื่อนลงจากด้านบน [delay] ใช้ทยอยแสดงหลายชิ้น
/// ลดการเคลื่อนไหว = แสดงทันที ต้องการเล่นใหม่ให้เปลี่ยน key
class Appear extends StatefulWidget {
  const Appear({
    super.key,
    required this.child,
    this.offset = const Offset(0, 0.15),
    this.delay = Duration.zero,
    this.duration = Motion.medium,
  });

  final Widget child;
  final Offset offset;
  final Duration delay;
  final Duration duration;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final Animation<double> _curve;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      // เปิดลดการเคลื่อนไหวระหว่างกำลังเล่น: จบทันที
      if (Motion.reduced(context) && _controller.isAnimating) {
        _controller.value = 1;
      }
      return;
    }
    _started = true;
    final total = widget.delay + widget.duration;
    final start = total == Duration.zero
        ? 0.0
        : widget.delay.inMicroseconds / total.inMicroseconds;
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Motion.enter),
    );
    if (Motion.reduced(context) || total == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.duration = total;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween(begin: widget.offset, end: Offset.zero).animate(_curve),
        child: widget.child,
      ),
    );
  }
}
