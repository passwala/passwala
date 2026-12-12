import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';

/// Custom Vector Illustration for Onboarding Screen 3:
/// Concept: "Your Neighbourhood, Connected."
///
/// Composition:
/// - Central elegant orange location pin with a clean white 'P' symbol inside.
/// - Connected neighbourhood ecosystem with 5 visual elements:
///   1. Local shop with storefront
///   2. Service professional with tools
///   3. Ride vehicle
///   4. Two people connecting (community avatars)
///   5. Event ticket & celebration
/// - Subtle dotted connection paths and soft decorative circles.
class OnboardingThreeIllustration extends StatelessWidget {
  final double width;
  final double height;

  const OnboardingThreeIllustration({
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
          // 1. Background Neighbourhood Roads, Ambient Circles & Connector Paths
          Positioned.fill(
            child: CustomPaint(painter: _NeighbourhoodMeshPainter()),
          ),

          // 2. Central Pin: Orange Location Pin with White 'P' Symbol
          Center(child: _buildCentralPinWithP()),

          // 3. Element 1: Local Shop with Storefront (Top-Left)
          Positioned(
            left: width * 0.04,
            top: height * 0.04,
            child: _buildNeighbourhoodCard(
              icon: Icons.storefront_rounded,
              label: 'Local Shop',
              accentColor: AppColors.primary,
              bgTint: AppColors.lightOrange,
              tiltAngle: -0.04,
            ),
          ),

          // 4. Element 2: Service Professional with Tools (Top-Right)
          Positioned(
            right: width * 0.04,
            top: height * 0.04,
            child: _buildNeighbourhoodCard(
              icon: Icons.home_repair_service_rounded,
              label: 'Services',
              accentColor: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF3C7),
              tiltAngle: 0.04,
            ),
          ),

          // 5. Element 3: Ride Vehicle on Road (Mid-Left)
          Positioned(
            left: width * 0.01,
            top: height * 0.40,
            child: _buildNeighbourhoodCard(
              icon: FeatureFlags.showRides
                  ? Icons.directions_car_filled_rounded
                  : Icons.local_grocery_store_rounded,
              label: FeatureFlags.showRides ? 'Rides' : 'Grocery',
              accentColor: AppColors.secondary,
              bgTint: const Color(0xFFFFEDD5),
              tiltAngle: -0.02,
            ),
          ),

          // 6. Element 4: Two People Connecting (Mid-Right)
          Positioned(
            right: width * 0.01,
            top: height * 0.40,
            child: _buildNeighbourhoodCard(
              icon: FeatureFlags.showCommunity
                  ? Icons.people_alt_rounded
                  : Icons.local_offer_rounded,
              label: FeatureFlags.showCommunity ? 'Connect' : 'Offers',
              accentColor: const Color(0xFFEA580C),
              bgTint: const Color(0xFFFFECE5),
              tiltAngle: 0.02,
            ),
          ),

          // 7. Element 5: Event Ticket & Celebration (Bottom-Center / Bottom-Right)
          Positioned(
            right: width * 0.16,
            bottom: height * 0.02,
            child: _buildNeighbourhoodCard(
              icon: Icons.local_activity_rounded,
              label: 'Experiences',
              accentColor: const Color(0xFFF59E0B),
              bgTint: const Color(0xFFFEF9C3),
              tiltAngle: -0.03,
            ),
          ),
        ],
      ),
    );
  }

  /// Central elegant orange location pin with clean white 'P' symbol inside
  Widget _buildCentralPinWithP() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 54,
          height: 68,
          child: CustomPaint(painter: _CentralPinWithPPainter()),
        ),
        const SizedBox(height: 2),
        // Ground Contact Shadow
        Container(
          width: 32,
          height: 6.5,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  /// Floating neighbourhood card with category icon & micro-label
  Widget _buildNeighbourhoodCard({
    required IconData icon,
    required String label,
    required Color accentColor,
    required Color bgTint,
    required double tiltAngle,
  }) {
    return Transform.rotate(
      angle: tiltAngle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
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
              color: accentColor.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            Text(
              label,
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

/// Custom painter for neighbourhood paths, connection lines & pulse rings
class _NeighbourhoodMeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2 - 4);

    // 1. Soft Warm Radial Glow in center
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.lightOrange.withValues(alpha: 0.70),
          AppColors.lightOrange.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: 100))
      ..isAntiAlias = true;

    canvas.drawCircle(center, 100, glowPaint);

    // 2. Neighbourhood Curved Road Underlay
    final roadPaint = Paint()
      ..color = const Color(0xFFFFF4EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Road 1 (Sweeping from left to bottom-right)
    final roadPath = Path();
    roadPath.moveTo(w * 0.06, h * 0.44);
    roadPath.cubicTo(
      w * 0.25,
      h * 0.35,
      w * 0.35,
      h * 0.65,
      center.dx,
      center.dy + 8,
    );
    roadPath.cubicTo(
      w * 0.65,
      h * 0.65,
      w * 0.75,
      h * 0.85,
      w * 0.85,
      h * 0.85,
    );
    canvas.drawPath(roadPath, roadPaint);

    // 3. Subtle Dotted Centerlines on Road
    final roadDashPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    _drawDottedCurvedPath(canvas, roadPath, roadDashPaint);

    // 4. Mesh Connector Lines from Hub to all Satellite Nodes
    final meshPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..isAntiAlias = true;

    _drawDashedLine(canvas, center, Offset(w * 0.20, h * 0.12), meshPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.80, h * 0.12), meshPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.16, h * 0.48), meshPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.84, h * 0.48), meshPaint);
    _drawDashedLine(canvas, center, Offset(w * 0.65, h * 0.82), meshPaint);

    // Cross-connecting paths between nodes to show interconnected neighbourhood
    final secondaryMeshPaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    _drawDashedLine(
      canvas,
      Offset(w * 0.20, h * 0.12),
      Offset(w * 0.16, h * 0.48),
      secondaryMeshPaint,
    );
    _drawDashedLine(
      canvas,
      Offset(w * 0.80, h * 0.12),
      Offset(w * 0.84, h * 0.48),
      secondaryMeshPaint,
    );
    _drawDashedLine(
      canvas,
      Offset(w * 0.84, h * 0.48),
      Offset(w * 0.65, h * 0.82),
      secondaryMeshPaint,
    );

    // 5. Small Cute Mini Location Pin Drops on the Neighbourhood Paths
    _drawMiniLocationMarker(canvas, Offset(w * 0.34, h * 0.42));
    _drawMiniLocationMarker(canvas, Offset(w * 0.68, h * 0.36));
    _drawMiniLocationMarker(canvas, Offset(w * 0.36, h * 0.76));

    // 6. Ambient Floating Sparkles / Decorative Circles
    final decoPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(w * 0.48, h * 0.18), 2.5, decoPaint);
    canvas.drawCircle(Offset(w * 0.54, h * 0.84), 2.0, decoPaint);
    canvas.drawCircle(
      Offset(w * 0.12, h * 0.80),
      3.0,
      decoPaint..color = AppColors.secondary.withValues(alpha: 0.20),
    );
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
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

  void _drawDottedCurvedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      const dashLength = 4.0;
      const spaceLength = 5.0;
      while (distance < metric.length) {
        final next = distance + dashLength;
        final extract = metric.extractPath(
          distance,
          next > metric.length ? metric.length : next,
        );
        canvas.drawPath(extract, paint);
        distance += dashLength + spaceLength;
      }
    }
  }

  void _drawMiniLocationMarker(Canvas canvas, Offset pos) {
    final markerPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(pos, 3.5, markerPaint);
    canvas.drawCircle(pos, 1.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Central Location Pin with a clean white 'P' symbol inside its counter
class _CentralPinWithPPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Pin Body Path
    final pinPath = Path();
    final center = Offset(w / 2, h * 0.38);
    final radius = w * 0.46;

    // Rounded bulb top
    pinPath.addArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.80,
      math.pi * 1.40,
    );
    // Tapering to sharp bottom point
    pinPath.lineTo(w / 2, h * 0.96);
    pinPath.close();

    // Soft drop shadow
    final shadowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.32)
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

    // Specular highlight on top-left curve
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

    // Inner White Circular Aperture / Badge
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius * 0.52, whitePaint);

    // Clean stylized orange 'P' symbol inside the white aperture
    final pGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF7A00), Color(0xFFFF4800)],
    ).createShader(Rect.fromCircle(center: center, radius: radius * 0.4));

    final pPaint = Paint()
      ..shader = pGradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Stylized mini 'P'
    final pw = radius * 0.62;
    final ph = radius * 0.72;
    final px = center.dx - pw * 0.46;
    final py = center.dy - ph * 0.50;

    final pPath = Path();
    pPath.moveTo(px + pw * 0.16, py + ph * 0.92);
    pPath.lineTo(px + pw * 0.16, py + ph * 0.08);
    pPath.lineTo(px + pw * 0.62, py + ph * 0.08);
    pPath.cubicTo(
      px + pw * 0.96,
      py + ph * 0.08,
      px + pw * 0.96,
      py + ph * 0.56,
      px + pw * 0.62,
      py + ph * 0.56,
    );
    pPath.lineTo(px + pw * 0.40, py + ph * 0.56);
    pPath.lineTo(px + pw * 0.40, py + ph * 0.92);
    pPath.close();

    // Inner counter of 'P'
    final pInner = Path();
    pInner.moveTo(px + pw * 0.38, py + ph * 0.24);
    pInner.lineTo(px + pw * 0.58, py + ph * 0.24);
    pInner.cubicTo(
      px + pw * 0.74,
      py + ph * 0.24,
      px + pw * 0.74,
      py + ph * 0.40,
      px + pw * 0.58,
      py + ph * 0.40,
    );
    pInner.lineTo(px + pw * 0.38, py + ph * 0.40);
    pInner.close();

    final finalP = Path.combine(PathOperation.difference, pPath, pInner);
    canvas.drawPath(finalP, pPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
