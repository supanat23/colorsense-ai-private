import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import 'motion.dart';

/// จุดที่หน้าใหม่ขยายออกมา ส่งเป็น `extra` ตอนเปิดหน้า
///
/// เก็บเป็นสัดส่วนของจอ (0..1) เพื่อให้ยังหดกลับถูกที่เมื่อหมุนเครื่อง
@immutable
class RevealOrigin {
  const RevealOrigin(this.fraction);

  factory RevealOrigin.at(Offset point, Size screen) =>
      RevealOrigin(Offset(point.dx / screen.width, point.dy / screen.height));

  final Offset fraction;

  Offset within(Size size) =>
      Offset(fraction.dx * size.width, fraction.dy * size.height);
}

/// วงกลมที่ขยายจากจุดเริ่มจนคลุมทั้งจอ
class RevealClipper extends CustomClipper<Path> {
  const RevealClipper({required this.origin, required this.progress});

  /// รัศมีเริ่มต้น (เท่าปุ่มกล้อง)
  static const double startRadius = 32;

  final RevealOrigin origin;
  final double progress;

  double radiusFor(Size size) {
    final c = origin.within(size);
    final far = Offset(
      math.max(c.dx, size.width - c.dx),
      math.max(c.dy, size.height - c.dy),
    ).distance;
    return startRadius + (far - startRadius) * progress;
  }

  @override
  Path getClip(Size size) => Path()
    ..addOval(
      Rect.fromCircle(center: origin.within(size), radius: radiusFor(size)),
    );

  @override
  bool shouldReclip(RevealClipper old) =>
      old.progress != progress || old.origin != origin;
}

/// หน้าที่ขยายออกจาก [origin] และหดกลับไปที่เดิมเมื่อย้อน
///
/// ช่วงแรกแสดงพื้นสีของธีม แล้วเนื้อหาค่อยปรากฏ จึงไม่เห็นจอดำระหว่างกล้องกำลังเปิด
/// เปิด "ลดการเคลื่อนไหว" ไว้: เปลี่ยนหน้าทันที
Page<void> revealPage(
  BuildContext context, {
  required LocalKey key,
  required RevealOrigin origin,
  required Widget child,
  String? name,
}) {
  final duration = Motion.of(context, Motion.reveal);
  return CustomTransitionPage<void>(
    key: key,
    name: name,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, _, child) {
      final t = context.tokens;
      return AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final value = Motion.revealCurve.transform(animation.value);
          final cover = 1 - const Interval(0.45, 1).transform(animation.value);
          return ClipPath(
            clipper: RevealClipper(origin: origin, progress: value),
            clipBehavior: animation.value == 1 ? Clip.none : Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                child!,
                if (cover > 0)
                  IgnorePointer(
                    child: ColoredBox(
                      color: Color.lerp(
                        t.background,
                        t.button,
                        cover,
                      )!.withValues(alpha: cover),
                    ),
                  ),
              ],
            ),
          );
        },
      );
    },
    child: child,
  );
}
