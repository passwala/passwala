import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Passwala – OTP Verification Vector Illustration
///
/// Concept:
/// - Smartphone silhouette with subtle gradient surface
/// - Verification shield with orange security check symbol
/// - Six small OTP dots
/// - Minimal orange decorative elements & ambient glow
class OtpVerificationIllustration extends StatelessWidget {
  final double width;
  final double height;

  const OtpVerificationIllustration({
    super.key,
    this.width = 170,
    this.height = 145,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _OtpIllustrationPainter()),
    );
  }
}

class _OtpIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // 1. Ambient warm radial background glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.lightOrange.withValues(alpha: 0.70),
          AppColors.lightOrange.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 72))
      ..isAntiAlias = true;

    canvas.drawCircle(center, 72, glowPaint);

    // 2. Decorative subtle concentric circles
    final orbitPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    canvas.drawCircle(center, 62, orbitPaint);

    // 3. Central Smartphone Device Outline
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w / 2, h / 2 - 4), width: 78, height: 110),
      const Radius.circular(16),
    );

    // Phone shadow
    canvas.drawRRect(
      phoneRect.shift(const Offset(0, 6)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.06)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Phone body fill
    final phonePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFFFFBF8), Color(0xFFFFF4EC)],
      ).createShader(phoneRect.outerRect)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(phoneRect, phonePaint);

    // Phone border
    final phoneBorderPaint = Paint()
      ..color = const Color(0xFFEDEDED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(phoneRect, phoneBorderPaint);

    // Phone dynamic island notch
    final notchPaint = Paint()
      ..color = const Color(0xFF262626)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, h / 2 - 50),
          width: 22,
          height: 3.5,
        ),
        const Radius.circular(2),
      ),
      notchPaint,
    );

    // 4. Central Verification Shield
    final shieldCenter = Offset(w / 2, h / 2 - 12);
    final shieldPath = Path();
    shieldPath.moveTo(shieldCenter.dx, shieldCenter.dy - 22);
    shieldPath.quadraticBezierTo(
      shieldCenter.dx + 18,
      shieldCenter.dy - 22,
      shieldCenter.dx + 20,
      shieldCenter.dy - 6,
    );
    shieldPath.quadraticBezierTo(
      shieldCenter.dx + 20,
      shieldCenter.dy + 14,
      shieldCenter.dx,
      shieldCenter.dy + 24,
    );
    shieldPath.quadraticBezierTo(
      shieldCenter.dx - 20,
      shieldCenter.dy + 14,
      shieldCenter.dx - 20,
      shieldCenter.dy - 6,
    );
    shieldPath.quadraticBezierTo(
      shieldCenter.dx - 18,
      shieldCenter.dy - 22,
      shieldCenter.dx,
      shieldCenter.dy - 22,
    );
    shieldPath.close();

    // Shield shadow
    canvas.drawPath(
      shieldPath.shift(const Offset(0, 4)),
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Shield gradient fill
    final shieldGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF9426), Color(0xFFFF6B00), Color(0xFFFF4800)],
    ).createShader(shieldPath.getBounds());

    canvas.drawPath(
      shieldPath,
      Paint()
        ..shader = shieldGradient
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );

    // Shield inner subtle highlight rim
    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Security Checkmark symbol inside Shield
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkPath = Path();
    checkPath.moveTo(shieldCenter.dx - 7, shieldCenter.dy + 1);
    checkPath.lineTo(shieldCenter.dx - 2, shieldCenter.dy + 6);
    checkPath.lineTo(shieldCenter.dx + 8, shieldCenter.dy - 5);

    canvas.drawPath(checkPath, checkPaint);

    // 5. Six Small OTP Dots below the shield inside phone
    final double dotsY = h / 2 + 25;
    const double dotRadius = 2.4;
    const double dotSpacing = 8.5;
    final double startX = (w / 2) - ((5 * dotSpacing) / 2);

    for (int i = 0; i < 6; i++) {
      final dotOffset = Offset(startX + (i * dotSpacing), dotsY);
      final isFilled = i < 3; // First 3 filled as in realistic typing indicator

      final dotPaint = Paint()
        ..color = isFilled ? AppColors.primary : const Color(0xFFD4D4D4)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(dotOffset, dotRadius, dotPaint);

      if (isFilled) {
        canvas.drawCircle(
          dotOffset,
          dotRadius + 1.2,
          Paint()
            ..color = AppColors.primary.withValues(alpha: 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8,
        );
      }
    }

    // Phone home indicator bar
    final homeBarPaint = Paint()
      ..color = const Color(0xFFD4D4D4)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, h / 2 + 42),
          width: 26,
          height: 2.2,
        ),
        const Radius.circular(1.5),
      ),
      homeBarPaint,
    );

    // 6. Minimal decorative orange sparkles/floating elements
    _drawSparkle(
      canvas,
      Offset(w * 0.16, h * 0.28),
      3.5,
      AppColors.primary.withValues(alpha: 0.5),
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.84, h * 0.32),
      4.2,
      AppColors.secondary.withValues(alpha: 0.6),
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.20, h * 0.72),
      3.0,
      AppColors.secondary.withValues(alpha: 0.5),
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.82, h * 0.68),
      3.8,
      AppColors.primary.withValues(alpha: 0.55),
    );
  }

  void _drawSparkle(Canvas canvas, Offset offset, double radius, Color color) {
    canvas.drawCircle(
      offset,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      offset,
      radius * 0.45,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
