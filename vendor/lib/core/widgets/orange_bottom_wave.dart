import 'package:flutter/material.dart';

class OrangeBottomWave extends StatelessWidget {
  final double height;
  final bool isSubtle;

  const OrangeBottomWave({
    super.key,
    this.height = 140,
    this.isSubtle = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _WavePainter(isSubtle: isSubtle),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final bool isSubtle;

  _WavePainter({required this.isSubtle});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background softer wave
    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: isSubtle
            ? [
                const Color(0xFFFF8A24).withValues(alpha: 0.25),
                const Color(0xFFFFB067).withValues(alpha: 0.15),
              ]
            : [
                const Color(0xFFFF8A24),
                const Color(0xFFFFB067),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final bgPath = Path();
    bgPath.moveTo(0, h * 0.45);
    bgPath.cubicTo(w * 0.3, h * 0.15, w * 0.65, h * 0.75, w, h * 0.35);
    bgPath.lineTo(w, h);
    bgPath.lineTo(0, h);
    bgPath.close();
    canvas.drawPath(bgPath, bgPaint);

    // Foreground rich orange wave
    final fgPaint = Paint()
      ..shader = LinearGradient(
        colors: isSubtle
            ? [
                const Color(0xFFFF6B00).withValues(alpha: 0.4),
                const Color(0xFFFF8A24).withValues(alpha: 0.3),
              ]
            : [
                const Color(0xFFFF6B00),
                const Color(0xFFFF8A24),
              ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final fgPath = Path();
    fgPath.moveTo(0, h * 0.6);
    fgPath.cubicTo(w * 0.35, h * 0.85, w * 0.7, h * 0.3, w, h * 0.55);
    fgPath.lineTo(w, h);
    fgPath.lineTo(0, h);
    fgPath.close();
    canvas.drawPath(fgPath, fgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CitylineBottomSilhouette extends StatelessWidget {
  final double height;

  const CitylineBottomSilhouette({
    super.key,
    this.height = 70,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _CitylinePainter(),
      ),
    );
  }
}

class _CitylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFF6B00).withValues(alpha: 0.22),
          const Color(0xFFFF8A24).withValues(alpha: 0.08),
        ],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final path = Path();
    path.moveTo(0, h);

    // Generate a geometric cityscape silhouette
    final double unit = w / 26;
    final heights = [
      0.35, 0.45, 0.25, 0.55, 0.40, 0.65, 0.30, 0.50,
      0.75, 0.45, 0.35, 0.60, 0.40, 0.70, 0.50, 0.30,
      0.55, 0.45, 0.65, 0.35, 0.50, 0.40, 0.60, 0.30,
      0.45, 0.25
    ];

    double currentX = 0;
    for (int i = 0; i < heights.length; i++) {
      final buildingTop = h * (1.0 - heights[i]);
      path.lineTo(currentX, buildingTop);
      currentX += unit;
      path.lineTo(currentX, buildingTop);
    }

    path.lineTo(w, h);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
