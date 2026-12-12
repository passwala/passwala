import 'package:flutter/material.dart';

/// Renders the real official Google multi-colored emblem.
class GoogleBrandIcon extends StatelessWidget {
  final double size;

  const GoogleBrandIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icon/google_icon.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return CustomPaint(
          size: Size(size, size),
          painter: _GoogleLogoPainter(),
        );
      },
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = w / 2;
    final strokeWidth = w * 0.22;
    final arcRadius = radius - strokeWidth / 2;

    final rect = Rect.fromCircle(center: center, radius: arcRadius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // 1. Blue Bar
    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;

    final barRect = Rect.fromLTWH(
      center.dx - strokeWidth * 0.15,
      center.dy - strokeWidth / 2,
      radius - strokeWidth * 0.15 + strokeWidth / 2,
      strokeWidth,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(barRect, Radius.circular(strokeWidth * 0.2)),
      bluePaint,
    );

    // 2. Blue arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.15, 0.95, false, paint);

    // 3. Green arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.8, 1.45, false, paint);

    // 4. Yellow arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.25, 1.35, false, paint);

    // 5. Red arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, 3.6, 1.55, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
