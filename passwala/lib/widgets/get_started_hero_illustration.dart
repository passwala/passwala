import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';

/// Custom Vector Hero Illustration for Get Started Screen (Screen 05):
/// Concept:
/// - Central smartphone with a vibrant Passwala 'P' symbol on screen.
/// - Nearby shop, service, ride, and event badges.
/// - Subtle neighbourhood/location theme with soft orange decorative elements.
class GetStartedHeroIllustration extends StatelessWidget {
  final double width;
  final double height;

  const GetStartedHeroIllustration({
    super.key,
    this.width = 320,
    this.height = 230,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Background Ambient Glow & Neighbourhood Path Curves
          Positioned.fill(
            child: CustomPaint(painter: _GetStartedMeshPainter()),
          ),

          // 2. Central Smartphone Device with Passwala 'P'
          Center(child: _buildCentralSmartphone()),

          // 3. Floating Badge 1: Nearby Shop (Top-Left)
          Positioned(
            left: width * 0.06,
            top: height * 0.08,
            child: _buildFloatingBadge(
              icon: Icons.storefront_rounded,
              label: 'Shops',
              color: AppColors.primary,
              bgTint: AppColors.lightOrange,
              tilt: -0.04,
            ),
          ),

          // 4. Floating Badge 2: Services (Top-Right)
          Positioned(
            right: width * 0.06,
            top: height * 0.08,
            child: _buildFloatingBadge(
              icon: Icons.home_repair_service_rounded,
              label: 'Services',
              color: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF3C7),
              tilt: 0.04,
            ),
          ),

          // 5. Floating Badge 3: Rides (Bottom-Left)
          Positioned(
            left: width * 0.04,
            bottom: height * 0.12,
            child: _buildFloatingBadge(
              icon: FeatureFlags.showRides
                  ? Icons.directions_car_filled_rounded
                  : Icons.local_grocery_store_rounded,
              label: FeatureFlags.showRides ? 'Rides' : 'Grocery',
              color: AppColors.secondary,
              bgTint: const Color(0xFFFFEDD5),
              tilt: 0.03,
            ),
          ),

          // 6. Floating Badge 4: Events (Bottom-Right)
          Positioned(
            right: width * 0.04,
            bottom: height * 0.12,
            child: _buildFloatingBadge(
              icon: Icons.celebration_rounded,
              label: 'Events',
              color: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF9C3),
              tilt: -0.03,
            ),
          ),
        ],
      ),
    );
  }

  /// Central Smartphone displaying the Passwala Core Symbol
  Widget _buildCentralSmartphone() {
    return Container(
      width: 96,
      height: 165,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEDEDED), width: 3.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Screen Surface Background
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFFBF8),
                      Colors.white,
                      Color(0xFFFFF4EB),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Dynamic Island Notch
                    const SizedBox(height: 7),
                    Container(
                      width: 26,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: const Color(0xFF262626),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Central Passwala Brand 'P' Symbol
                    Image.asset(
                      'assets/images/passwala_p_logo.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 8),

                    // "Near You" Location Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 8,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            'NEAR YOU',
                            style: GoogleFonts.poppins(
                              fontSize: 7.0,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Home indicator
                    Container(
                      width: 32,
                      height: 2.5,
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4D4D4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Specular Glass Sheen
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 60,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(19),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.50),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Floating service icon badge with label
  Widget _buildFloatingBadge({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgTint,
    required double tilt,
  }) {
    return Transform.rotate(
      angle: tilt,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: color.withValues(alpha: 0.22), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: color.withValues(alpha: 0.10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: bgTint,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for background ambient circles and connecting rays
class _GetStartedMeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2 - 2);

    // Warm radial glow in background
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.lightOrange.withValues(alpha: 0.65),
          AppColors.lightOrange.withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 100))
      ..isAntiAlias = true;

    canvas.drawCircle(center, 100, glowPaint);

    // Concentric subtle orbit ring
    final ringPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..isAntiAlias = true;

    canvas.drawCircle(center, 88, ringPaint);

    // Connecting dashed rays from central smartphone to floating tiles
    final rayPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    _drawDashedRay(canvas, center, Offset(w * 0.24, h * 0.16), rayPaint);
    _drawDashedRay(canvas, center, Offset(w * 0.76, h * 0.16), rayPaint);
    _drawDashedRay(canvas, center, Offset(w * 0.22, h * 0.76), rayPaint);
    _drawDashedRay(canvas, center, Offset(w * 0.78, h * 0.76), rayPaint);

    // Mini location markers
    final markerPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(w * 0.32, h * 0.44), 3.0, markerPaint);
    canvas.drawCircle(
      Offset(w * 0.32, h * 0.44),
      1.2,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(Offset(w * 0.70, h * 0.46), 3.0, markerPaint);
    canvas.drawCircle(
      Offset(w * 0.70, h * 0.46),
      1.2,
      Paint()..color = Colors.white,
    );
  }

  void _drawDashedRay(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    const dash = 4.0;
    const space = 4.0;
    final count = (dist / (dash + space)).floor();

    for (int i = 0; i < count; i++) {
      final t1 = (i * (dash + space)) / dist;
      final t2 = ((i * (dash + space)) + dash) / dist;
      canvas.drawLine(
        Offset(p1.dx + dx * t1, p1.dy + dy * t1),
        Offset(p1.dx + dx * t2, p1.dy + dy * t2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
