import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/color_tokens.dart';
import '../theme/mascot_palette.dart';
import '../ui/motion.dart';
import 'orb_state.dart';

/// เวลาพักระหว่างการขยับแต่ละรอบตอนว่าง และความยาวของแต่ละรอบ
///
/// ตอนว่างขยับเป็นรอบที่จบในตัว จอจึงได้หยุดวาดเป็นช่วง ๆ ประหยัดแบตเตอรี่
const Duration octopusIdleRest = Duration(milliseconds: 1600);
const Duration octopusIdleMove = Duration(milliseconds: 2800);

/// น้องหมึกหนวด 7 สี วาดด้วยโค้ดทั้งตัว ท่าทางเปลี่ยนตาม [state]
///
/// ลดการเคลื่อนไหวของระบบ = นิ่งทุกสถานะ แต่หน้าตายังต่างกันตามสถานะ
class OctopusMascot extends StatefulWidget {
  const OctopusMascot({
    super.key,
    required this.state,
    required this.size,
    this.level = 0,
  });

  final OrbState state;
  final double size;

  /// ระดับเสียงที่ได้ยินตอนกำลังฟัง (0..1)
  final double level;

  @override
  State<OctopusMascot> createState() => _OctopusMascotState();
}

class _OctopusMascotState extends State<OctopusMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(vsync: this);
  Timer? _rest;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = Motion.reduced(context);
    _sync();
  }

  @override
  void didUpdateWidget(OctopusMascot old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _sync();
  }

  @override
  void dispose() {
    _rest?.cancel();
    _anim.dispose();
    super.dispose();
  }

  void _sync() {
    _rest?.cancel();
    _rest = null;
    _anim
      ..stop()
      ..value = 0;
    if (_reduceMotion) return;
    void loop(int ms) {
      _anim
        ..duration = Duration(milliseconds: ms)
        ..repeat();
    }

    switch (widget.state) {
      case OrbState.listening:
        loop(1400);
      case OrbState.processing:
        loop(1800);
      case OrbState.speaking:
        loop(1200);
      case OrbState.error:
        _anim
          ..duration = const Duration(milliseconds: 600)
          ..forward();
      case OrbState.idle:
        _scheduleIdle();
      case OrbState.offline:
        break;
    }
  }

  void _scheduleIdle() {
    _rest = Timer(octopusIdleRest, () {
      if (!mounted) return;
      _anim.duration = octopusIdleMove;
      _anim.forward(from: 0).then((_) {
        if (!mounted || widget.state != OrbState.idle) return;
        _anim.value = 0;
        _scheduleIdle();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final outline = context.tokens.surface;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) => CustomPaint(
          key: const Key('octopus'),
          size: Size.square(widget.size),
          painter: OctopusPainter(
            state: widget.state,
            progress: _anim.value,
            level: _reduceMotion ? 0 : widget.level.clamp(0.0, 1.0),
            outline: outline,
          ),
        ),
      ),
    );
  }
}

/// วาดน้องหมึกในกรอบ 100x100 หน่วย แล้วย่อขยายตามขนาดจริง
///
/// - idle: ลอยขึ้นลง กะพริบตา หนวดพลิ้ว
/// - listening: ตาโต หนวดโบกแรงขึ้นตามเสียง มีคลื่นเสียงสองข้าง
/// - processing: ตามองขึ้น มีฟองความคิด
/// - speaking: ปากขยับ
/// - offline: หลับตา สีซีด
/// - error: ส่ายหัว ปากคว่ำ
class OctopusPainter extends CustomPainter {
  const OctopusPainter({
    required this.state,
    required this.progress,
    required this.level,
    required this.outline,
  });

  final OrbState state;
  final double progress;
  final double level;

  /// ขอบนอกแบบสติกเกอร์ ให้ตัดกับพื้นหลังทุกธีม
  final Color outline;

  Color _c(Color c) {
    if (state != OrbState.offline) return c;
    final grey = (c.r * 0.3 + c.g * 0.59 + c.b * 0.11);
    return Color.lerp(
      c,
      Color.from(alpha: 1, red: grey, green: grey, blue: grey),
      0.75,
    )!;
  }

  Path _tentacle(int i, double phase) {
    final u = (i - 3) / 3;
    final amp = switch (state) {
      OrbState.listening => 3.0 + 3 * level,
      OrbState.speaking => 2.6,
      OrbState.offline => 0.0,
      _ => 2.2,
    };
    // ความถี่เป็นจำนวนเต็ม ปลายรอบจึงต่อกับต้นรอบพอดี
    final speed = state == OrbState.listening ? 2 : 1;
    final sway = amp * math.sin(phase * speed + i * 0.9);
    final droop = state == OrbState.offline ? 5.0 : 0.0;
    final tip = Offset(
      50 + u * 40 + sway,
      90 - 16 * u * u + droop * u * u + sway * 0.4,
    );
    return Path()
      ..moveTo(50 + u * 15, 58)
      ..cubicTo(
        50 + u * 20,
        76,
        50 + u * 34 + sway * 0.5,
        95 - 5 * u * u,
        tip.dx,
        tip.dy,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final phase = 2 * math.pi * progress;
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);

    final bob = switch (state) {
      OrbState.offline || OrbState.error => 0.0,
      OrbState.listening => -1.5 * math.sin(phase) - 2 * level,
      // ลอยเหนือเงาเสมอ แม้ช่วงที่หยุดขยับ
      _ => -3 - 3 * math.sin(phase),
    };
    _shadow(canvas, bob);
    final shake = state == OrbState.error
        ? math.sin(progress * math.pi * 6) * 5 * (1 - progress)
        : 0.0;
    canvas.translate(shake, bob);

    final head = Path()
      ..moveTo(50, 13)
      ..cubicTo(72, 13, 79, 29, 78, 44)
      ..cubicTo(77, 60, 66, 68, 50, 68)
      ..cubicTo(34, 68, 23, 60, 22, 44)
      ..cubicTo(21, 29, 28, 13, 50, 13)
      ..close();
    final arms = [for (var i = 0; i < 7; i++) _tentacle(i, phase)];
    // เส้นนอกก่อน เส้นกลางทับด้านหน้า
    const order = [0, 6, 1, 5, 2, 4, 3];

    Paint line(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = c;

    // ขอบสติกเกอร์
    for (final a in arms) {
      canvas.drawPath(a, line(outline, 15));
    }
    canvas.drawPath(head, line(outline, 5));

    for (final i in order) {
      final color = _c(MascotPalette.tentacles[i]);
      canvas
        ..drawPath(
          arms[i],
          line(Color.lerp(color, MascotPalette.ink, 0.35)!, 11.5),
        )
        ..drawPath(arms[i], line(color, 9.5));
      // ปุ่มดูดเล็ก ๆ ตามหนวด
      for (final m in arms[i].computeMetrics()) {
        for (final f in [0.62, 0.78, 0.93]) {
          final p = m.getTangentForOffset(m.length * f)?.position;
          if (p == null) continue;
          canvas.drawCircle(
            p,
            1.5,
            Paint()..color = Color.lerp(color, MascotPalette.glint, 0.6)!,
          );
        }
      }
    }

    const headRect = Rect.fromLTRB(21, 13, 79, 68);
    canvas
      ..drawPath(
        head,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.5),
            radius: 1.05,
            colors: [
              _c(MascotPalette.headLight),
              _c(MascotPalette.head),
              _c(MascotPalette.headDark),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(headRect),
      )
      ..save()
      ..translate(37, 24)
      ..rotate(-0.55)
      ..drawOval(
        const Rect.fromLTRB(-7, -3.5, 7, 3.5),
        Paint()..color = MascotPalette.glint.withValues(alpha: 0.55),
      )
      ..restore();

    _face(canvas, line);
    _extras(canvas, line, phase);
    canvas.restore();
  }

  /// เงาบนพื้น ยิ่งลอยสูงยิ่งเล็กและจาง ช่วยให้เห็นว่าตัวลอยอยู่
  void _shadow(Canvas canvas, double bob) {
    final lift = (-bob / 6).clamp(0.0, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 96),
        width: 62 - 14 * lift,
        height: 7 - 2 * lift,
      ),
      Paint()..color = MascotPalette.ink.withValues(alpha: 0.32 - 0.12 * lift),
    );
  }

  void _face(Canvas canvas, Paint Function(Color, double) line) {
    const ink = MascotPalette.ink;
    final cheek = Paint()
      ..color = _c(MascotPalette.cheek).withValues(alpha: 0.75);
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(31, 53), width: 9, height: 5.5),
        cheek,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(69, 53), width: 9, height: 5.5),
        cheek,
      );

    // กะพริบตาหนึ่งครั้งกลางรอบตอนว่าง
    final blink = state == OrbState.idle
        ? 1 - (1 - ((progress - 0.5).abs() / 0.05)).clamp(0.0, 1.0)
        : 1.0;
    final look = state == OrbState.processing
        ? const Offset(1.8, -3)
        : Offset.zero;
    final r = state == OrbState.listening ? 7.0 + level : 5.6;
    for (final x in [39.5, 60.5]) {
      final c = Offset(x, 45) + look;
      if (state == OrbState.offline) {
        canvas.drawArc(
          Rect.fromCenter(center: c, width: 11, height: 8),
          0.2,
          math.pi - 0.4,
          false,
          line(ink, 2.4),
        );
        continue;
      }
      if (blink < 0.25) {
        canvas.drawLine(
          c - const Offset(5, 0),
          c + const Offset(5, 0),
          line(ink, 2.4),
        );
        continue;
      }
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 1.85, height: r * 2.2 * blink),
        Paint()..color = ink,
      );
      final glint = Paint()..color = MascotPalette.glint;
      canvas
        ..drawCircle(c + Offset(-r * 0.28, -r * 0.42 * blink), r * 0.34, glint)
        ..drawCircle(c + Offset(r * 0.32, r * 0.4 * blink), r * 0.17, glint);
      if (state == OrbState.error) {
        // คิ้วตกแบบกังวล
        final side = x < 50 ? -1.0 : 1.0;
        canvas.drawLine(
          Offset(x + side * 5, 38),
          Offset(x - side * 3, 34.5),
          line(ink, 2),
        );
      }
    }

    const m = Offset(50, 53);
    switch (state) {
      case OrbState.speaking:
        // อ้าปากแม้ภาพนิ่ง (progress = 0) เพื่อให้ท่าต่างจากตอนว่าง
        final open = 4 + 3.5 * math.sin(progress * math.pi * 6).abs();
        final rect = Rect.fromCenter(
          center: m + const Offset(0, 1.5),
          width: 9,
          height: open,
        );
        canvas
          ..drawOval(rect, Paint()..color = _c(MascotPalette.mouth))
          ..drawOval(rect, line(ink, 1.6));
      case OrbState.error:
        canvas.drawArc(
          Rect.fromCenter(center: m + const Offset(0, 4), width: 10, height: 7),
          math.pi + 0.3,
          math.pi - 0.6,
          false,
          line(ink, 2.2),
        );
      case OrbState.processing:
        canvas.drawCircle(m + const Offset(1, 1), 2, line(ink, 1.8));
      case OrbState.idle || OrbState.listening || OrbState.offline:
        canvas.drawArc(
          Rect.fromCenter(center: m, width: 11, height: 8),
          0.25,
          math.pi - 0.5,
          false,
          line(ink, 2.2),
        );
    }
  }

  void _extras(
    Canvas canvas,
    Paint Function(Color, double) line,
    double phase,
  ) {
    switch (state) {
      case OrbState.listening:
        for (var k = 0; k < 2; k++) {
          final p = (progress + k / 2) % 1;
          final c = _c(MascotPalette.head).withValues(alpha: 1 - p * 0.8);
          final radius = 31 + 9 * p;
          for (final start in [-0.45, math.pi - 0.45]) {
            canvas.drawArc(
              Rect.fromCircle(center: const Offset(50, 41), radius: radius),
              start,
              0.9,
              false,
              line(c, 2.2),
            );
          }
        }
      case OrbState.processing:
        const at = [Offset(77, 20), Offset(83, 13), Offset(91, 7)];
        for (var i = 0; i < 3; i++) {
          final pulse = 0.5 + 0.5 * math.sin(phase - i * 0.9);
          final r = 2.0 + i * 1.1 + pulse;
          canvas
            ..drawCircle(at[i], r, Paint()..color = outline)
            ..drawCircle(at[i], r, line(MascotPalette.head, 1.4));
        }
      case OrbState.idle ||
          OrbState.speaking ||
          OrbState.offline ||
          OrbState.error:
        break;
    }
  }

  @override
  bool shouldRepaint(OctopusPainter old) =>
      old.state != state ||
      old.progress != progress ||
      old.level != level ||
      old.outline != outline;
}
