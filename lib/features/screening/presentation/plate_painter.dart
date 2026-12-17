import 'package:material_ui/material_ui.dart';

import '../application/plate_generator.dart';

/// วาดแผ่นภาพคัดกรอง
///
/// สีทั้งหมดในแผ่นเป็นสิ่งเร้าทดสอบ จึงคงที่และไม่ขึ้นกับธีม
/// (ข้อยกเว้นของกฎห้าม hardcode สีใน CLAUDE.md)
class PlatePainter extends CustomPainter {
  PlatePainter(this.spec) : _dots = generatePlate(spec);

  final PlateSpec spec;
  final List<PlateDot> _dots;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    const bg = plateBackgroundRgb;
    canvas.drawCircle(
      Offset(s / 2, s / 2),
      s / 2,
      Paint()..color = Color.fromARGB(255, bg.r, bg.g, bg.b),
    );
    final paint = Paint()..isAntiAlias = true;
    for (final d in _dots) {
      paint.color = Color.fromARGB(255, d.r, d.g, d.b);
      canvas.drawCircle(Offset(d.x * s, d.y * s), d.radius * s, paint);
    }
  }

  @override
  bool shouldRepaint(PlatePainter oldDelegate) => oldDelegate.spec != spec;
}

/// แผ่นภาพสี่เหลี่ยมจัตุรัสขนาดไม่เกิน [maxSize]
class ScreeningPlate extends StatelessWidget {
  const ScreeningPlate({
    super.key,
    required this.spec,
    required this.semanticLabel,
    this.maxSize = 340,
  });

  final PlateSpec spec;
  final String semanticLabel;
  final double maxSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxSize, maxHeight: maxSize),
        child: AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            key: ValueKey('plate_${spec.id}'),
            painter: PlatePainter(spec),
          ),
        ),
      ),
    );
  }
}
