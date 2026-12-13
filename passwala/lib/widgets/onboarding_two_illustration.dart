import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';

/// Custom Vector Illustration for Onboarding Screen 2:
/// Concept: A smartphone-inspired central composition showing Passwala as an
/// all-in-one platform, surrounded by 6 elegant floating service tiles:
/// 1. Near Shops – storefront icon
/// 2. Services – tools icon
/// 3. Rides – vehicle icon
/// 4. Communication – chat icon
/// 5. Book Shows – movie ticket icon
/// 6. Events – celebration icon
class OnboardingTwoIllustration extends StatelessWidget {
  final double width;
  final double height;

  const OnboardingTwoIllustration({
    super.key,
    this.width = 320,
    this.height = 255,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Background Ambient Glow & Radiating Flow Lines
          Positioned.fill(child: CustomPaint(painter: _PlatformGlowPainter())),

          // 2. Central Smartphone Device Composition
          Center(child: _buildCentralSmartphone()),

          // 3. Tile 1: Near Shops (Top-Left)
          Positioned(
            left: width * 0.04,
            top: height * 0.04,
            child: _buildFloatingTile(
              icon: Icons.storefront_rounded,
              title: 'Near Shops',
              accentColor: AppColors.primary,
              bgTint: AppColors.lightOrange,
              elevationAngle: -0.04,
            ),
          ),

          // 4. Tile 2: Services (Top-Right)
          Positioned(
            right: width * 0.04,
            top: height * 0.04,
            child: _buildFloatingTile(
              icon: Icons.home_repair_service_rounded,
              title: 'Services',
              accentColor: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF3C7),
              elevationAngle: 0.04,
            ),
          ),

          // 5. Tile 3: Rides (Mid-Left)
          Positioned(
            left: width * 0.01,
            top: height * 0.38,
            child: _buildFloatingTile(
              icon: FeatureFlags.showRides
                  ? Icons.directions_car_filled_rounded
                  : Icons.local_grocery_store_rounded,
              title: FeatureFlags.showRides ? 'Rides' : 'Grocery',
              accentColor: AppColors.secondary,
              bgTint: const Color(0xFFFFEDD5),
              elevationAngle: -0.02,
            ),
          ),

          // 6. Tile 4: Communication (Mid-Right)
          Positioned(
            right: width * 0.01,
            top: height * 0.38,
            child: _buildFloatingTile(
              icon: FeatureFlags.showCommunity
                  ? Icons.forum_rounded
                  : Icons.local_offer_rounded,
              title: FeatureFlags.showCommunity ? 'Chat' : 'Offers',
              accentColor: const Color(0xFFEA580C),
              bgTint: const Color(0xFFFFEDD5),
              elevationAngle: 0.02,
            ),
          ),

          // 7. Tile 5: Book Shows (Bottom-Left)
          Positioned(
            left: width * 0.06,
            bottom: height * 0.03,
            child: _buildFloatingTile(
              icon: FeatureFlags.showMovies
                  ? Icons.confirmation_number_rounded
                  : Icons.local_pharmacy_rounded,
              title: FeatureFlags.showMovies ? 'Book Shows' : 'Pharmacy',
              accentColor: const Color(0xFFFF5200),
              bgTint: const Color(0xFFFFEDD5),
              elevationAngle: 0.03,
            ),
          ),

          // 8. Tile 6: Events (Bottom-Right)
          Positioned(
            right: width * 0.06,
            bottom: height * 0.03,
            child: _buildFloatingTile(
              icon: Icons.celebration_rounded,
              title: 'Events',
              accentColor: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF9C3),
              elevationAngle: -0.03,
            ),
          ),
        ],
      ),
    );
  }

  /// Central Apple-inspired smartphone displaying the Passwala core symbol
  Widget _buildCentralSmartphone() {
    return Container(
      width: 106,
      height: 182,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDEDED), width: 3.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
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
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFF9F5),
                      Colors.white,
                      Color(0xFFFFF7ED),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    // Dynamic Island / Speaker notch
                    const SizedBox(height: 7),
                    Container(
                      width: 30,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFF262626),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),

                    const Spacer(flex: 1),

                    // Central Passwala Brand Symbol
                    Image.asset(
                      'assets/images/passwala_p_logo.png',
                      width: 50,
                      height: 50,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 8),

                    // Mini "One App" Indicator Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'ALL-IN-ONE',
                        style: GoogleFonts.poppins(
                          fontSize: 7.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Bottom Home Indicator Bar
                    Container(
                      width: 36,
                      height: 3,
                      margin: const EdgeInsets.only(bottom: 7),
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

          // Glass Reflection Sheen
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 70,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.45),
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

  /// Floating service tile showing category icon and clean title
  Widget _buildFloatingTile({
    required IconData icon,
    required String title,
    required Color accentColor,
    required Color bgTint,
    required double elevationAngle,
  }) {
    return Transform.rotate(
      angle: elevationAngle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.22),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: accentColor.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Pill
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: bgTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: accentColor),
            ),
            const SizedBox(width: 6),
            // Title
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 10.5,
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

/// Custom painter for background platform glow and connector pulses
class _PlatformGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Warm radial glow radiating from behind the phone
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.16),
          AppColors.lightOrange.withValues(alpha: 0.22),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 105))
      ..isAntiAlias = true;

    canvas.drawCircle(center, 105, glowPaint);

    // Dynamic connector paths linking tiles to the phone
    final linePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    // Dotted curved connection paths
    _drawCurvedDottedLine(
      canvas,
      Offset(w * 0.25, h * 0.14),
      Offset(w * 0.40, h * 0.35),
      linePaint,
    );
    _drawCurvedDottedLine(
      canvas,
      Offset(w * 0.75, h * 0.14),
      Offset(w * 0.60, h * 0.35),
      linePaint,
    );
    _drawCurvedDottedLine(
      canvas,
      Offset(w * 0.22, h * 0.48),
      Offset(w * 0.38, h * 0.50),
      linePaint,
    );
    _drawCurvedDottedLine(
      canvas,
      Offset(w * 0.78, h * 0.48),
      Offset(w * 0.62, h * 0.50),
      linePaint,
    );
    _drawCurvedDottedLine(
      canvas,
      Offset(w * 0.26, h * 0.82),
      Offset(w * 0.40, h * 0.65),
      linePaint,
    );
    _drawCurvedDottedLine(
      canvas,
      Offset(w * 0.74, h * 0.82),
      Offset(w * 0.60, h * 0.65),
      linePaint,
    );
  }

  void _drawCurvedDottedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    const dash = 4.0;
    const space = 4.0;
    final count = (distance / (dash + space)).floor();

    for (int i = 0; i < count; i++) {
      final t1 = (i * (dash + space)) / distance;
      final t2 = ((i * (dash + space)) + dash) / distance;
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
