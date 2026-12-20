import 'package:material_ui/material_ui.dart';

/// แถบสไลเดอร์ที่ส่วนที่เลือกแล้วเป็นสีไล่ (ธีมทดลอง)
class GradientSliderTrackShape extends SliderTrackShape
    with BaseSliderTrackShape {
  const GradientSliderTrackShape(this.gradient);

  final Gradient gradient;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final radius = Radius.circular(rect.height / 2);
    final canvas = context.canvas;
    final inactive = sliderTheme.inactiveTrackColor;
    if (inactive != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = inactive,
      );
    }
    final ltr = textDirection == TextDirection.ltr;
    final active = ltr
        ? Rect.fromLTRB(rect.left, rect.top, thumbCenter.dx, rect.bottom)
        : Rect.fromLTRB(thumbCenter.dx, rect.top, rect.right, rect.bottom);
    if (active.width <= 0) return;
    final paint = Paint();
    if (isEnabled) {
      paint.shader = gradient.createShader(rect, textDirection: textDirection);
    } else {
      paint.color =
          sliderTheme.disabledActiveTrackColor ??
          sliderTheme.inactiveTrackColor ??
          sliderTheme.thumbColor!;
    }
    canvas.drawRRect(RRect.fromRectAndRadius(active, radius), paint);
  }
}

/// วาดขอบสีไล่รอบรูปทรงมุมโค้ง (ปุ่มรองของธีมทดลอง)
class GradientOutlinePainter extends CustomPainter {
  const GradientOutlinePainter({
    required this.gradient,
    required this.radius,
    this.width = 2,
  });

  final Gradient gradient;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = radius.clamp(0, size.shortestSide / 2).toDouble();
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(width / 2), Radius.circular(r)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = gradient.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GradientOutlinePainter old) =>
      old.gradient != gradient || old.radius != radius || old.width != width;
}
