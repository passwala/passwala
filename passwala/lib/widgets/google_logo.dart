import 'package:flutter/material.dart';

/// Official Google 'G' Vector Logo Widget
/// Renders the pixel-perfect, 100% authentic 4-color Google G icon
/// using exact official geometry and brand colors:
/// - Blue:   #4285F4
/// - Green:  #34A853
/// - Yellow: #FBBC05
/// - Red:    #EA4335
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _OfficialGoogleLogoPainter(),
      ),
    );
  }
}

class _OfficialGoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;

    // --- BLUE (#4285F4) ---
    final bluePaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final bluePath = Path()
      ..moveTo(s * 22.56, s * 12.25)
      ..cubicTo(
        s * 22.56,
        s * 11.47,
        s * 22.49,
        s * 10.72,
        s * 22.36,
        s * 10.00,
      )
      ..lineTo(s * 12.00, s * 10.00)
      ..lineTo(s * 12.00, s * 14.26)
      ..lineTo(s * 17.92, s * 14.26)
      ..cubicTo(
        s * 17.66,
        s * 15.63,
        s * 16.88,
        s * 16.79,
        s * 15.71,
        s * 17.57,
      )
      ..lineTo(s * 15.71, s * 20.34)
      ..lineTo(s * 19.28, s * 20.34)
      ..cubicTo(
        s * 21.36,
        s * 18.42,
        s * 22.56,
        s * 15.60,
        s * 22.56,
        s * 12.25,
      )
      ..close();
    canvas.drawPath(bluePath, bluePaint);

    // --- GREEN (#34A853) ---
    final greenPaint = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final greenPath = Path()
      ..moveTo(s * 12.00, s * 23.00)
      ..cubicTo(
        s * 14.97,
        s * 23.00,
        s * 17.46,
        s * 22.02,
        s * 19.28,
        s * 20.34,
      )
      ..lineTo(s * 15.71, s * 17.57)
      ..cubicTo(
        s * 14.73,
        s * 18.23,
        s * 13.48,
        s * 18.63,
        s * 12.00,
        s * 18.63,
      )
      ..cubicTo(s * 9.14, s * 18.63, s * 6.71, s * 16.70, s * 5.84, s * 14.10)
      ..lineTo(s * 2.18, s * 14.10)
      ..lineTo(s * 2.18, s * 16.94)
      ..cubicTo(s * 3.99, s * 20.53, s * 7.70, s * 23.00, s * 12.00, s * 23.00)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // --- YELLOW (#FBBC05) ---
    final yellowPaint = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final yellowPath = Path()
      ..moveTo(s * 5.84, s * 14.09)
      ..cubicTo(s * 5.62, s * 13.43, s * 5.49, s * 12.73, s * 5.49, s * 12.00)
      ..cubicTo(s * 5.49, s * 11.27, s * 5.62, s * 10.57, s * 5.84, s * 9.91)
      ..lineTo(s * 5.84, s * 7.07)
      ..lineTo(s * 2.18, s * 7.07)
      ..cubicTo(s * 1.43, s * 8.55, s * 1.00, s * 10.22, s * 1.00, s * 12.00)
      ..cubicTo(s * 1.00, s * 13.78, s * 1.43, s * 15.45, s * 2.18, s * 16.93)
      ..lineTo(s * 5.03, s * 14.71)
      ..lineTo(s * 5.84, s * 14.09)
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);

    // --- RED (#EA4335) ---
    final redPaint = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final redPath = Path()
      ..moveTo(s * 12.00, s * 5.38)
      ..cubicTo(s * 13.62, s * 5.38, s * 15.06, s * 5.94, s * 16.21, s * 7.02)
      ..lineTo(s * 19.36, s * 3.87)
      ..cubicTo(s * 17.45, s * 2.09, s * 14.97, s * 1.00, s * 12.00, s * 1.00)
      ..cubicTo(s * 7.70, s * 1.00, s * 3.99, s * 3.47, s * 2.18, s * 7.07)
      ..lineTo(s * 5.84, s * 9.91)
      ..cubicTo(s * 6.71, s * 7.31, s * 9.14, s * 5.38, s * 12.00, s * 5.38)
      ..close();
    canvas.drawPath(redPath, redPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
