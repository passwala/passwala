import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CitySkylineIllustration extends StatelessWidget {
  final double height;
  final bool isWhiteMode;

  const CitySkylineIllustration({
    super.key,
    this.height = 125,
    this.isWhiteMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _VectorSkylinePainter(isWhiteMode: isWhiteMode),
      ),
    );
  }
}

class _VectorSkylinePainter extends CustomPainter {
  final bool isWhiteMode;
  _VectorSkylinePainter({required this.isWhiteMode});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Distant Architectural City Skyline (Towers, domes, spires)
    final distantPaint = Paint()
      ..color = isWhiteMode
          ? Colors.white.withValues(alpha: 0.18)
          : const Color(0xFFFFE0CC).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final distPath = Path();
    distPath.moveTo(0, h);
    distPath.lineTo(0, h * 0.45);
    distPath.lineTo(w * 0.08, h * 0.45);
    distPath.lineTo(w * 0.08, h * 0.30);
    distPath.lineTo(w * 0.12, h * 0.20); // Spire dome
    distPath.lineTo(w * 0.16, h * 0.30);
    distPath.lineTo(w * 0.16, h * 0.50);
    distPath.lineTo(w * 0.28, h * 0.50);
    distPath.lineTo(w * 0.28, h * 0.35);
    distPath.lineTo(w * 0.36, h * 0.35);
    distPath.lineTo(w * 0.40, h * 0.18); // High tower
    distPath.lineTo(w * 0.44, h * 0.35);
    distPath.lineTo(w * 0.52, h * 0.35);
    distPath.lineTo(w * 0.52, h * 0.46);
    distPath.lineTo(w * 0.64, h * 0.46);
    distPath.lineTo(w * 0.64, h * 0.28);
    distPath.lineTo(w * 0.72, h * 0.20); // Dome
    distPath.lineTo(w * 0.78, h * 0.28);
    distPath.lineTo(w * 0.78, h * 0.50);
    distPath.lineTo(w * 0.90, h * 0.50);
    distPath.lineTo(w * 0.90, h * 0.38);
    distPath.lineTo(w, h * 0.38);
    distPath.lineTo(w, h);
    distPath.close();
    canvas.drawPath(distPath, distantPaint);

    // 2. Near City Buildings
    final nearPaint = Paint()
      ..color = isWhiteMode
          ? Colors.white.withValues(alpha: 0.26)
          : const Color(0xFFFFCFA8).withValues(alpha: 0.88)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final nearPath = Path();
    nearPath.moveTo(0, h);
    nearPath.lineTo(0, h * 0.60);
    nearPath.lineTo(w * 0.06, h * 0.60);
    nearPath.lineTo(w * 0.06, h * 0.48);
    nearPath.lineTo(w * 0.14, h * 0.48);
    nearPath.lineTo(w * 0.14, h * 0.62);
    nearPath.lineTo(w * 0.25, h * 0.62);
    nearPath.lineTo(w * 0.25, h * 0.42);
    nearPath.lineTo(w * 0.32, h * 0.42);
    nearPath.lineTo(w * 0.32, h * 0.65);
    nearPath.lineTo(w * 0.60, h * 0.65);
    nearPath.lineTo(w * 0.60, h * 0.45);
    nearPath.lineTo(w * 0.68, h * 0.45);
    nearPath.lineTo(w * 0.68, h * 0.60);
    nearPath.lineTo(w * 0.85, h * 0.60);
    nearPath.lineTo(w * 0.85, h * 0.48);
    nearPath.lineTo(w, h * 0.48);
    nearPath.lineTo(w, h);
    nearPath.close();
    canvas.drawPath(nearPath, nearPaint);

    // 3. Rolling Hill Horizon
    final hillPaint = Paint()
      ..color = isWhiteMode
          ? const Color(0xFFFFF0E5).withValues(alpha: 0.96)
          : const Color(0xFFFDE8D4)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final hill = Path();
    hill.moveTo(0, h);
    hill.lineTo(0, h * 0.74);
    hill.quadraticBezierTo(w * 0.5, h * 0.62, w, h * 0.72);
    hill.lineTo(w, h);
    hill.close();
    canvas.drawPath(hill, hillPaint);

    // 4. Winding Perspective Highway Road Sweeping Forward
    final roadPaint = Paint()
      ..color = isWhiteMode ? const Color(0xFFFF5200) : AppColors.primary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final road = Path();
    road.moveTo(w * 0.49, h * 0.66);
    road.quadraticBezierTo(w * 0.46, h * 0.84, w * 0.24, h);
    road.lineTo(w * 0.76, h);
    road.quadraticBezierTo(w * 0.54, h * 0.84, w * 0.53, h * 0.66);
    road.close();
    canvas.drawPath(road, roadPaint);

    // 5. Dashed Center Lane Markings
    final dashPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final dash = Path();
    dash.moveTo(w * 0.51, h * 0.70);
    dash.quadraticBezierTo(w * 0.50, h * 0.85, w * 0.50, h * 0.98);
    canvas.drawPath(dash, dashPaint);

    // 6. Cute Trees Along the Horizon
    final treePaint = Paint()
      ..color = isWhiteMode
          ? Colors.white.withValues(alpha: 0.7)
          : const Color(0xFF81C784)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(Offset(w * 0.15, h * 0.71), 10, treePaint);
    canvas.drawCircle(Offset(w * 0.22, h * 0.69), 13, treePaint);
    canvas.drawCircle(Offset(w * 0.80, h * 0.69), 12, treePaint);
    canvas.drawCircle(Offset(w * 0.88, h * 0.71), 9, treePaint);

    // 7. Orange Taxi / Car on Road
    final carPaint = Paint()
      ..color = isWhiteMode ? Colors.white : const Color(0xFFFF9800)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final carRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.42, h * 0.75),
        width: 24,
        height: 12,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(carRect, carPaint);

    final wheelPaint = Paint()..color = const Color(0xFF262626);
    canvas.drawCircle(Offset(w * 0.39, h * 0.81), 2.8, wheelPaint);
    canvas.drawCircle(Offset(w * 0.45, h * 0.81), 2.8, wheelPaint);

    // 8. Location Pin on Road Horizon
    final pinCenter = Offset(w * 0.51, h * 0.64);
    final pinPaint = Paint()
      ..color = isWhiteMode ? Colors.white : AppColors.primary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(pinCenter, 8.5, pinPaint);

    final pinInnerPaint = Paint()
      ..color = isWhiteMode ? AppColors.primary : Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawCircle(pinCenter, 3.8, pinInnerPaint);
  }

  @override
  bool shouldRepaint(covariant _VectorSkylinePainter oldDelegate) =>
      oldDelegate.isWhiteMode != isWhiteMode;
}
