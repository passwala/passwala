import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';

/// Custom Vector Illustration for Onboarding Screen 1:
/// Features a central vibrant orange location pin surrounded by 6 category icon badges:
/// - Shop icon
/// - Service icon
/// - Ride icon
/// - Communication icon
/// - Movie ticket icon
/// - Event icon
class OnboardingOneIllustration extends StatelessWidget {
  final double width;
  final double height;

  const OnboardingOneIllustration({
    super.key,
    this.width = 320,
    this.height = 250,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Orbital concentric pulse rings & connector rays
          Positioned.fill(child: CustomPaint(painter: _HubOrbitsPainter())),

          // 2. Central 3D Location Pin with ground shadow
          Center(child: _buildCentralPin()),

          // 3. Node 1: Shop Icon (Top-Left)
          Positioned(
            left: width * 0.08,
            top: height * 0.04,
            child: _buildCategoryBadge(
              icon: Icons.storefront_rounded,
              label: 'Shops',
              accentColor: AppColors.primary,
              bgTint: AppColors.lightOrange,
            ),
          ),

          // 4. Node 2: Service Icon (Top-Right)
          Positioned(
            right: width * 0.08,
            top: height * 0.04,
            child: _buildCategoryBadge(
              icon: Icons.home_repair_service_rounded,
              label: 'Services',
              accentColor: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF3C7),
            ),
          ),

          // 5. Node 3: Ride Icon (Mid-Left)
          Positioned(
            left: width * 0.02,
            top: height * 0.38,
            child: _buildCategoryBadge(
              icon: FeatureFlags.showRides
                  ? Icons.directions_car_filled_rounded
                  : Icons.local_grocery_store_rounded,
              label: FeatureFlags.showRides ? 'Rides' : 'Grocery',
              accentColor: AppColors.secondary,
              bgTint: const Color(0xFFFFEDD5),
            ),
          ),

          // 6. Node 4: Communication Icon (Mid-Right)
          Positioned(
            right: width * 0.02,
            top: height * 0.38,
            child: _buildCategoryBadge(
              icon: FeatureFlags.showCommunity
                  ? Icons.forum_rounded
                  : Icons.local_offer_rounded,
              label: FeatureFlags.showCommunity ? 'Connect' : 'Offers',
              accentColor: const Color(0xFFEA580C),
              bgTint: const Color(0xFFFFEDD5),
            ),
          ),

          // 7. Node 5: Movie Ticket Icon (Bottom-Left)
          Positioned(
            left: width * 0.10,
            bottom: height * 0.04,
            child: _buildCategoryBadge(
              icon: FeatureFlags.showMovies
                  ? Icons.confirmation_number_rounded
                  : Icons.local_pharmacy_rounded,
              label: FeatureFlags.showMovies ? 'Shows' : 'Pharmacy',
              accentColor: const Color(0xFFFF5200),
              bgTint: const Color(0xFFFFEDD5),
            ),
          ),

          // 8. Node 6: Event Icon (Bottom-Right)
          Positioned(
            right: width * 0.10,
            bottom: height * 0.04,
            child: _buildCategoryBadge(
              icon: Icons.celebration_rounded,
              label: 'Events',
              accentColor: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF9C3),
            ),
          ),
        ],
      ),
    );
  }

  /// Center 3D Location Pin with ground shadow and crisp inner counter
  Widget _buildCentralPin() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pin Body
        SizedBox(
          width: 54,
          height: 68,
          child: CustomPaint(painter: _CentralPinPainter()),
        ),
        const SizedBox(height: 2),
        // Ground Contact Shadow
        Container(
          width: 28,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  /// Apple-styled floating category badge with icon and label pill
  Widget _buildCategoryBadge({
    required IconData icon,
    required String label,
    required Color accentColor,
    required Color bgTint,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Squircle Icon Container
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.20),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: accentColor.withValues(alpha: 0.10),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: bgTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accentColor),
            ),
          ),
        ),
        const SizedBox(height: 4),
        // Minimal Category Label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFEDEDED), width: 0.8),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom painter for the orbital rings, radar glow, and dashed connector lines
class _HubOrbitsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2 - 4);

    // 1. Soft radial pulse glow in background
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.lightOrange.withValues(alpha: 0.65),
          AppColors.lightOrange.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 95))
      ..isAntiAlias = true;

    canvas.drawCircle(center, 95, glowPaint);

    // 2. Inner circular ripple ring
    final innerRingPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    canvas.drawCircle(center, 54, innerRingPaint);

    // 3. Outer dashed orbital ring
    final outerRingPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..isAntiAlias = true;

    _drawDashedCircle(canvas, center, 96, outerRingPaint);

    // 4. Subtle connector rays extending from center towards nodes
    final rayPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    _drawDashedLine(canvas, center, Offset(w * 0.18, h * 0.14), rayPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.82, h * 0.14), rayPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.14, h * 0.48), rayPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.86, h * 0.48), rayPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.20, h * 0.82), rayPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.80, h * 0.82), rayPaint);
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    const dashCount = 28;
    const sweep = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      if (i.isEven) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          i * sweep,
          sweep * 0.65,
          false,
          paint,
        );
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    const dashLength = 4.0;
    const dashSpace = 4.0;
    final dashes = (distance / (dashLength + dashSpace)).floor();

    for (int i = 0; i < dashes; i++) {
      final startFrac = (i * (dashLength + dashSpace)) / distance;
      final endFrac = ((i * (dashLength + dashSpace)) + dashLength) / distance;
      canvas.drawLine(
        Offset(p1.dx + dx * startFrac, p1.dy + dy * startFrac),
        Offset(p1.dx + dx * endFrac, p1.dy + dy * endFrac),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for the central orange location pin
class _CentralPinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Pin Body Path
    final pinPath = Path();
    final center = Offset(w / 2, h * 0.38);
    final radius = w * 0.46;

    // Top rounded bulb
    pinPath.addArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.80,
      math.pi * 1.40,
    );
    // Tapering to the sharp tip at bottom
    pinPath.lineTo(w / 2, h * 0.96);
    pinPath.close();

    // Soft drop shadow
    final shadowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(pinPath.shift(const Offset(0, 5)), shadowPaint);

    // Gradient Pin Body
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF9426), Color(0xFFFF6B00), Color(0xFFE54D00)],
      stops: [0.0, 0.55, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final pinPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(pinPath, pinPaint);

    // Top-left specular edge highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 2),
      math.pi * 0.95,
      math.pi * 0.50,
      false,
      highlightPaint,
    );

    // Inner White Circular Aperture
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius * 0.42, whitePaint);

    // Center Orange Dot
    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius * 0.18, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
