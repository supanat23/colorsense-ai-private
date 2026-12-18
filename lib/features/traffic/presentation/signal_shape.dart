import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../application/traffic_signal_classifier.dart';

/// รูปทรงของผล: แดง = แปดเหลี่ยม, เหลือง = สามเหลี่ยม, เขียว = วงกลม, ไม่แน่ใจ = สี่เหลี่ยมขอบ
class SignalShapePainter extends CustomPainter {
  const SignalShapePainter({
    required this.signal,
    required this.fill,
    required this.outline,
  });

  final TrafficSignal signal;
  final Color fill;
  final Color outline;

  static Path pathFor(TrafficSignal signal, Size size) {
    final c = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2;
    switch (signal) {
      case TrafficSignal.red:
        final p = Path();
        for (var i = 0; i < 8; i++) {
          final a = math.pi / 8 + i * math.pi / 4;
          final pt = c + Offset(math.cos(a) * r, math.sin(a) * r);
          i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
        }
        return p..close();
      case TrafficSignal.yellow:
        return Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r, c.dy + r * 0.8)
          ..lineTo(c.dx - r, c.dy + r * 0.8)
          ..close();
      case TrafficSignal.green:
        return Path()..addOval(Rect.fromCircle(center: c, radius: r));
      case TrafficSignal.unknown:
        return Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCircle(center: c, radius: r * 0.85),
            Radius.circular(r * 0.2),
          ),
        );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = pathFor(signal, Size(size.width - 4, size.height - 4));
    canvas.translate(2, 2);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(SignalShapePainter old) =>
      old.signal != signal || old.fill != fill || old.outline != outline;
}
