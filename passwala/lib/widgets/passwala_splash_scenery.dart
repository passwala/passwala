import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Top Decorative Shapes:
/// Top-left vibrant organic orange curve and top-right subtle concentric circular wave rings.
class PasswalaTopDecorations extends StatelessWidget {
  const PasswalaTopDecorations({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _TopDecorationsPainter()),
    );
  }
}

class _TopDecorationsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // --- 1. Top-Left Organic Curved Orange Accent ---
    final topLeftPath = Path();
    topLeftPath.moveTo(0, 0);
    topLeftPath.lineTo(0, h * 0.16);
    // Smooth bezier curve cutting across towards top
    topLeftPath.cubicTo(w * 0.12, h * 0.15, w * 0.32, h * 0.08, w * 0.44, 0);
    topLeftPath.close();

    final topLeftGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF5200), Color(0xFFFF7A00), Color(0xFFFFA63D)],
      stops: [0.0, 0.6, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w * 0.45, h * 0.18));

    final topLeftPaint = Paint()
      ..shader = topLeftGradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(topLeftPath, topLeftPaint);

    // --- 2. Top-Right Concentric Circular Wave Arcs ---
    // Subtle ambient circles inspired by modern Apple design
    final arcCenter = Offset(w * 1.02, -h * 0.02);
    final arcPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..isAntiAlias = true;

    // Inner ring
    canvas.drawCircle(arcCenter, w * 0.35, arcPaint);

    // Middle ring
    arcPaint.color = AppColors.primary.withValues(alpha: 0.08);
    canvas.drawCircle(arcCenter, w * 0.60, arcPaint);

    // Outer ring
    arcPaint.color = AppColors.primary.withValues(alpha: 0.04);
    canvas.drawCircle(arcCenter, w * 0.88, arcPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bottom Landscape:
/// Monochromatic warm city skyline with needle tower & buildings,
/// flying birds, sunrise glow, rolling orange hills with trees,
/// and a wide dynamic asphalt highway sweeping to the bottom-right!
class PasswalaLandscape extends StatelessWidget {
  final double height;

  const PasswalaLandscape({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _PasswalaLandscapePainter(),
      ),
    );
  }
}

class _PasswalaLandscapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Horizon line level
    final horizonY = h * 0.48;

    // --- 1. Soft Warm Sun / Sunrise Glow behind the skyline ---
    final sunGlowCenter = Offset(w * 0.82, horizonY * 0.72);
    final sunGlowRadius = w * 0.32;
    final sunPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              const Color(0xFFFFE0BA).withValues(alpha: 0.65),
              const Color(0xFFFFD4A0).withValues(alpha: 0.25),
              Colors.white.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(
            Rect.fromCircle(center: sunGlowCenter, radius: sunGlowRadius),
          )
      ..isAntiAlias = true;

    canvas.drawCircle(sunGlowCenter, sunGlowRadius, sunPaint);

    // --- 2. Flying Elements: Sleek Airplane with contrail & graceful soaring birds ---
    // Airplane soaring high over the city needle tower towards top-right
    _drawAirplane(canvas, Offset(w * 0.78, horizonY * 0.28), 16, -0.38);

    // Graceful soaring birds in warm amber tones
    _drawBird(canvas, Offset(w * 0.63, horizonY * 0.40), 9.0, -0.15);
    _drawBird(canvas, Offset(w * 0.70, horizonY * 0.46), 7.5, -0.08);
    _drawBird(canvas, Offset(w * 0.75, horizonY * 0.38), 6.5, -0.12);

    // --- 3. Distant City Skyline Silhouettes ---
    final skylineGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFFFFE6D1).withValues(alpha: 0.85),
        const Color(0xFFFFCFA8),
      ],
    ).createShader(Rect.fromLTWH(0, 0, w, horizonY + 20));

    final skylinePaint = Paint()
      ..shader = skylineGradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final skyline = Path();
    skyline.moveTo(0, horizonY + 30);

    // Far-left low building
    skyline.lineTo(0, horizonY - 20);
    skyline.lineTo(w * 0.06, horizonY - 20);
    // Building 1 (left)
    skyline.lineTo(w * 0.06, horizonY - 45);
    skyline.lineTo(w * 0.12, horizonY - 45);
    // Building 2
    skyline.lineTo(w * 0.12, horizonY - 60);
    skyline.lineTo(w * 0.16, horizonY - 60);
    skyline.lineTo(w * 0.16, horizonY - 35);
    // Building 3 (tall apartment)
    skyline.lineTo(w * 0.20, horizonY - 35);
    skyline.lineTo(w * 0.20, horizonY - 80);
    skyline.lineTo(w * 0.25, horizonY - 80);
    skyline.lineTo(w * 0.25, horizonY - 50);
    // Building 4
    skyline.lineTo(w * 0.30, horizonY - 50);
    skyline.lineTo(w * 0.30, horizonY - 70);
    skyline.lineTo(w * 0.34, horizonY - 70);
    skyline.lineTo(w * 0.34, horizonY - 30);
    // Lower center transition
    skyline.lineTo(w * 0.40, horizonY - 30);

    // --- Iconic Needle / Observation Tower in center (Space Needle style) ---
    skyline.lineTo(w * 0.44, horizonY - 40);
    skyline.lineTo(w * 0.448, horizonY - 95);
    // Observation saucer
    skyline.lineTo(w * 0.435, horizonY - 100);
    skyline.lineTo(w * 0.465, horizonY - 100);
    skyline.lineTo(w * 0.452, horizonY - 95);
    // Upper spire antenna
    skyline.lineTo(w * 0.451, horizonY - 130);
    skyline.lineTo(w * 0.449, horizonY - 130);
    skyline.lineTo(w * 0.448, horizonY - 95);
    skyline.lineTo(w * 0.46, horizonY - 40);

    // Right buildings
    skyline.lineTo(w * 0.52, horizonY - 40);
    skyline.lineTo(w * 0.52, horizonY - 65);
    skyline.lineTo(w * 0.58, horizonY - 65);
    // Building with antenna
    skyline.lineTo(w * 0.58, horizonY - 90);
    skyline.lineTo(w * 0.65, horizonY - 90);
    skyline.lineTo(w * 0.65, horizonY - 55);
    // Mid-tier office towers
    skyline.lineTo(w * 0.72, horizonY - 55);
    skyline.lineTo(w * 0.72, horizonY - 82);
    skyline.lineTo(w * 0.78, horizonY - 82);
    skyline.lineTo(w * 0.78, horizonY - 45);
    // Far-right towers
    skyline.lineTo(w * 0.85, horizonY - 45);
    skyline.lineTo(w * 0.85, horizonY - 70);
    skyline.lineTo(w * 0.92, horizonY - 70);
    skyline.lineTo(w * 0.92, horizonY - 30);
    skyline.lineTo(w, horizonY - 30);
    skyline.lineTo(w, horizonY + 30);
    skyline.close();

    canvas.drawPath(skyline, skylinePaint);

    // Subtle window details on buildings
    _drawWindowGrid(
      canvas,
      Rect.fromLTWH(w * 0.205, horizonY - 75, w * 0.04, 35),
    );
    _drawWindowGrid(
      canvas,
      Rect.fromLTWH(w * 0.59, horizonY - 85, w * 0.05, 40),
    );

    // --- 4. Rolling Orange Hills / Ground Horizon ---
    final hillPath = Path();
    hillPath.moveTo(0, h);
    hillPath.lineTo(0, horizonY + 8);
    hillPath.cubicTo(
      w * 0.25,
      horizonY + 2,
      w * 0.50,
      horizonY + 12,
      w * 0.75,
      horizonY + 4,
    );
    hillPath.quadraticBezierTo(w * 0.90, horizonY + 2, w, horizonY + 6);
    hillPath.lineTo(w, h);
    hillPath.close();

    final hillGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFF9D3B), Color(0xFFFF7A00)],
    ).createShader(Rect.fromLTWH(0, horizonY, w, h - horizonY));

    final hillPaint = Paint()
      ..shader = hillGradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(hillPath, hillPaint);

    // --- 5. Stylized Minimalist Orange Trees ---
    // Left Tree
    _drawStylizedTree(canvas, Offset(w * 0.10, horizonY + 10), 32);
    // Right Tree
    _drawStylizedTree(canvas, Offset(w * 0.92, horizonY + 6), 36);

    // --- 6. Foreground Dynamic Sweeping Asphalt Highway ---
    // In the reference image, the road begins around the center horizon (w * 0.54)
    // and sweeps smoothly down and curves out toward the bottom right!
    final roadPath = Path();

    // Road Outer Embankment (Orange shoulder)
    final shoulderPath = Path();
    shoulderPath.moveTo(w * 0.46, horizonY + 12);
    shoulderPath.cubicTo(w * 0.44, h * 0.62, w * 0.18, h * 0.78, w * 0.06, h);
    shoulderPath.lineTo(w, h);
    shoulderPath.lineTo(w, h * 0.72);
    shoulderPath.cubicTo(
      w * 0.96,
      h * 0.65,
      w * 0.68,
      horizonY + 14,
      w * 0.58,
      horizonY + 12,
    );
    shoulderPath.close();

    final shoulderPaint = Paint()
      ..color = const Color(0xFFFF8E26)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawPath(shoulderPath, shoulderPaint);

    // Main Dark Asphalt Surface
    // Starts at horizon and sweeps down towards right/bottom
    roadPath.moveTo(w * 0.48, horizonY + 12);
    roadPath.cubicTo(w * 0.46, h * 0.62, w * 0.22, h * 0.78, w * 0.10, h);
    roadPath.lineTo(w * 0.92, h);
    roadPath.cubicTo(
      w * 0.95,
      h * 0.85,
      w * 0.90,
      h * 0.70,
      w * 0.56,
      horizonY + 12,
    );
    roadPath.close();

    final asphaltGradient = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomRight,
      colors: [Color(0xFF4A4C55), Color(0xFF2E3036), Color(0xFF24262B)],
      stops: [0.0, 0.45, 1.0],
    ).createShader(Rect.fromLTWH(0, horizonY, w, h - horizonY));

    final roadPaint = Paint()
      ..shader = asphaltGradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(roadPath, roadPaint);

    // Crisp White Outer Boundary Stripes on Highway Edges
    final whiteEdgePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Left road edge line
    final leftEdge = Path();
    leftEdge.moveTo(w * 0.485, horizonY + 12);
    leftEdge.cubicTo(w * 0.465, h * 0.62, w * 0.225, h * 0.78, w * 0.105, h);
    canvas.drawPath(leftEdge, whiteEdgePaint);

    // Right road edge line
    final rightEdge = Path();
    rightEdge.moveTo(w * 0.555, horizonY + 12);
    rightEdge.cubicTo(w * 0.88, h * 0.70, w * 0.94, h * 0.85, w * 0.915, h);
    canvas.drawPath(rightEdge, whiteEdgePaint);

    // Orange Outer Curb Accent Line along the right edge
    final orangeCurbPaint = Paint()
      ..color = const Color(0xFFFF7A00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final orangeCurb = Path();
    orangeCurb.moveTo(w * 0.57, horizonY + 14);
    orangeCurb.cubicTo(w * 0.92, h * 0.72, w * 0.98, h * 0.86, w * 0.95, h);
    canvas.drawPath(orangeCurb, orangeCurbPaint);

    // Center Dashed White Lane Lines (Perspective Scaling)
    final dashPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // 4 perspective dashes along the center curve
    _drawHighwayDash(
      canvas,
      dashPaint,
      Offset(w * 0.52, horizonY + 22),
      8,
      2.5,
      -0.15,
    );
    _drawHighwayDash(
      canvas,
      dashPaint,
      Offset(w * 0.50, h * 0.64),
      16,
      3.5,
      0.40,
    );
    _drawHighwayDash(
      canvas,
      dashPaint,
      Offset(w * 0.44, h * 0.77),
      28,
      5.0,
      0.85,
    );
    _drawHighwayDash(
      canvas,
      dashPaint,
      Offset(w * 0.38, h * 0.92),
      44,
      7.5,
      0.95,
    );
  }

  void _drawAirplane(Canvas canvas, Offset pos, double size, double angle) {
    // 1. Vapor contrail trailing behind the airplane
    final trailPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              Colors.white.withValues(alpha: 0.0),
              const Color(0xFFFFD199).withValues(alpha: 0.4),
              const Color(0xFFFFB566).withValues(alpha: 0.75),
            ],
            stops: const [0.0, 0.6, 1.0],
          ).createShader(
            Rect.fromPoints(
              Offset(pos.dx - size * 6.5, pos.dy + size * 2.8),
              pos,
            ),
          )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final trailPath = Path();
    trailPath.moveTo(pos.dx - size * 6.5, pos.dy + size * 2.8);
    trailPath.quadraticBezierTo(
      pos.dx - size * 3.0,
      pos.dy + size * 1.5,
      pos.dx - size * 0.8,
      pos.dy + size * 0.35,
    );
    canvas.drawPath(trailPath, trailPaint);

    // 2. Airplane body (streamlined modern jet silhouette)
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    final planePaint = Paint()
      ..color = const Color(0xFFFF6200)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Fuselage
    final fuselage = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: size * 1.8,
        height: size * 0.36,
      ),
      Radius.circular(size * 0.18),
    );
    canvas.drawRRect(fuselage, planePaint);

    // Nose cone
    final nosePath = Path();
    nosePath.moveTo(size * 0.9, 0);
    nosePath.lineTo(size * 0.65, -size * 0.18);
    nosePath.lineTo(size * 0.65, size * 0.18);
    nosePath.close();
    canvas.drawPath(nosePath, planePaint);

    // Swept wings
    final wingPath = Path();
    wingPath.moveTo(-size * 0.1, 0);
    wingPath.lineTo(-size * 0.55, -size * 0.85);
    wingPath.lineTo(-size * 0.25, -size * 0.85);
    wingPath.lineTo(size * 0.35, 0);
    wingPath.lineTo(-size * 0.25, size * 0.85);
    wingPath.lineTo(-size * 0.55, size * 0.85);
    wingPath.close();
    canvas.drawPath(wingPath, planePaint);

    // Tail fin
    final tailPath = Path();
    tailPath.moveTo(-size * 0.7, 0);
    tailPath.lineTo(-size * 0.95, -size * 0.45);
    tailPath.lineTo(-size * 0.80, -size * 0.45);
    tailPath.lineTo(-size * 0.50, 0);
    tailPath.lineTo(-size * 0.80, size * 0.45);
    tailPath.lineTo(-size * 0.95, size * 0.45);
    tailPath.close();
    canvas.drawPath(tailPath, planePaint);

    canvas.restore();
  }

  void _drawBird(Canvas canvas, Offset pos, double wingspan, double angle) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    final birdPaint = Paint()
      ..color = const Color(0xFF8A4E29).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Graceful curved bird silhouette with tapered wings and body
    final path = Path();
    path.moveTo(-wingspan, 0);
    // Left wing upper curve
    path.quadraticBezierTo(
      -wingspan * 0.45,
      -wingspan * 0.42,
      0,
      -wingspan * 0.08,
    );
    // Right wing upper curve
    path.quadraticBezierTo(wingspan * 0.45, -wingspan * 0.42, wingspan, 0);
    // Right wing lower taper
    path.quadraticBezierTo(
      wingspan * 0.50,
      -wingspan * 0.26,
      0,
      wingspan * 0.12,
    );
    // Left wing lower taper
    path.quadraticBezierTo(-wingspan * 0.50, -wingspan * 0.26, -wingspan, 0);
    path.close();

    canvas.drawPath(path, birdPaint);
    canvas.restore();
  }

  void _drawWindowGrid(Canvas canvas, Rect rect) {
    final winPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    const rows = 4;
    const cols = 2;
    final rw = (rect.width - 4) / cols;
    final rh = (rect.height - 6) / rows;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              rect.left + 2 + c * rw,
              rect.top + 2 + r * rh,
              rw - 2,
              rh - 2,
            ),
            const Radius.circular(1),
          ),
          winPaint,
        );
      }
    }
  }

  void _drawStylizedTree(Canvas canvas, Offset base, double height) {
    // 1. Soft Ground Shadow underneath tree base
    final shadowPaint = Paint()
      ..color = const Color(0xFFCC5500).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(base.dx + 2, base.dy + 1),
        width: height * 0.75,
        height: 7,
      ),
      shadowPaint,
    );

    // 2. Trunk & Natural Branching (Warm Rich Dark Wood)
    final trunkPaint = Paint()
      ..color = const Color(0xFF3D1E0C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Main lower trunk
    canvas.drawLine(base, Offset(base.dx, base.dy - height * 0.36), trunkPaint);

    // Primary central upward stem (tapered)
    trunkPaint.strokeWidth = 2.4;
    canvas.drawLine(
      Offset(base.dx, base.dy - height * 0.36),
      Offset(base.dx, base.dy - height * 0.58),
      trunkPaint,
    );

    // Left branch fork
    trunkPaint.strokeWidth = 2.2;
    canvas.drawLine(
      Offset(base.dx, base.dy - height * 0.30),
      Offset(base.dx - height * 0.18, base.dy - height * 0.48),
      trunkPaint,
    );

    // Right branch fork
    trunkPaint.strokeWidth = 2.0;
    canvas.drawLine(
      Offset(base.dx, base.dy - height * 0.34),
      Offset(base.dx + height * 0.18, base.dy - height * 0.46),
      trunkPaint,
    );

    // 3. Multi-Lobed Lush Autumn Foliage Canopy
    final foliageRect = Rect.fromCircle(
      center: Offset(base.dx, base.dy - height * 0.65),
      radius: height * 0.45,
    );

    final foliagePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFA020), Color(0xFFFF7200), Color(0xFFE64E00)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(foliageRect)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Bottom-Left Lobe
    canvas.drawCircle(
      Offset(base.dx - height * 0.18, base.dy - height * 0.56),
      height * 0.28,
      foliagePaint,
    );

    // Bottom-Right Lobe
    canvas.drawCircle(
      Offset(base.dx + height * 0.18, base.dy - height * 0.54),
      height * 0.26,
      foliagePaint,
    );

    // Top-Center Main Crown Lobe
    canvas.drawCircle(
      Offset(base.dx, base.dy - height * 0.72),
      height * 0.32,
      foliagePaint,
    );

    // 4. Soft Golden Highlights on Upper Leaf Clusters
    final highlightPaint = Paint()
      ..color = const Color(0xFFFFBE5C).withValues(alpha: 0.65)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset(base.dx - height * 0.04, base.dy - height * 0.78),
      height * 0.18,
      highlightPaint,
    );

    canvas.drawCircle(
      Offset(base.dx - height * 0.19, base.dy - height * 0.62),
      height * 0.12,
      highlightPaint,
    );
  }

  void _drawHighwayDash(
    Canvas canvas,
    Paint paint,
    Offset center,
    double length,
    double width,
    double angle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: length, height: width),
      Radius.circular(width / 2),
    );
    canvas.drawRRect(rrect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bottom Circular Spinner with Orange Gradient & "Loading..." text
class PasswalaLoadingIndicator extends StatefulWidget {
  const PasswalaLoadingIndicator({super.key});

  @override
  State<PasswalaLoadingIndicator> createState() =>
      _PasswalaLoadingIndicatorState();
}

class _PasswalaLoadingIndicatorState extends State<PasswalaLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinnerController;

  @override
  void initState() {
    super.initState();
    _spinnerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _spinnerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Smooth rotating circular gradient spinner
        RotationTransition(
          turns: _spinnerController,
          child: SizedBox(
            width: 28,
            height: 28,
            child: CustomPaint(
              size: const Size(28, 28),
              painter: _GradientSpinnerPainter(),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Loading...',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFFFFFFF),
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _GradientSpinnerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = (w - 4) / 2;

    final sweepGradient = SweepGradient(
      startAngle: 0.0,
      endAngle: math.pi * 1.8,
      colors: [
        AppColors.primary.withValues(alpha: 0.0),
        AppColors.primary.withValues(alpha: 0.35),
        AppColors.primary,
      ],
      stops: const [0.0, 0.4, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    final paint = Paint()
      ..shader = sweepGradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      math.pi * 1.7,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
