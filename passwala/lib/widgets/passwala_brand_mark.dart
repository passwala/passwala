import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// PasswalaLogoMark – Uses the official Passwala logo image asset.
/// Falls back to a custom-painted P glyph if the asset is unavailable.
class PasswalaLogoMark extends StatelessWidget {
  final double size;
  final bool animateShimmer;

  const PasswalaLogoMark({
    super.key,
    this.size = 140,
    this.animateShimmer = false,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/passwala_p_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _FallbackLogoPainter()),
      ),
    );
  }
}

class _FallbackLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF9426), Color(0xFFFF6B00), Color(0xFFFF4800)],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path();
    path.moveTo(w * 0.22, h * 0.90);
    path.quadraticBezierTo(w * 0.16, h * 0.90, w * 0.16, h * 0.82);
    path.lineTo(w * 0.16, h * 0.22);
    path.quadraticBezierTo(w * 0.16, h * 0.08, w * 0.36, h * 0.08);
    path.lineTo(w * 0.64, h * 0.08);
    path.cubicTo(w * 0.98, h * 0.08, w * 0.98, h * 0.58, w * 0.64, h * 0.58);
    path.lineTo(w * 0.40, h * 0.58);
    path.quadraticBezierTo(w * 0.40, h * 0.78, w * 0.58, h * 0.86);
    path.quadraticBezierTo(w * 0.62, h * 0.90, w * 0.54, h * 0.92);
    path.quadraticBezierTo(w * 0.32, h * 0.92, w * 0.22, h * 0.90);
    path.close();

    final inner = Path();
    inner.moveTo(w * 0.38, h * 0.25);
    inner.lineTo(w * 0.58, h * 0.25);
    inner.cubicTo(w * 0.74, h * 0.25, w * 0.74, h * 0.42, w * 0.58, h * 0.42);
    inner.lineTo(w * 0.38, h * 0.42);
    inner.close();

    canvas.drawPath(Path.combine(PathOperation.difference, path, inner), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

/// Passwala Wordmark:
/// Features the custom stylized orange 'P', clean bold typography 'asswal',
/// and the final 'a' containing an orange directional navigation arrow!
class PasswalaWordmark extends StatelessWidget {
  final double fontSize;

  const PasswalaWordmark({super.key, this.fontSize = 44});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Stylized Orange 'P' Logo Glyph
        SizedBox(
          width: fontSize * 0.95,
          height: fontSize * 1.05,
          child: CustomPaint(
            size: Size(fontSize * 0.95, fontSize * 1.05),
            painter: _PasswalaGlyphPainter(),
          ),
        ),
        const SizedBox(width: 2),

        // Text "asswal" in bold dark charcoal
        Text(
          'asswal',
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -1.0,
            height: 1.0,
          ),
        ),

        // Final letter 'a' with embedded orange directional arrow inside its counter!
        SizedBox(
          width: fontSize * 0.68,
          height: fontSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'a',
                style: GoogleFonts.poppins(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -1.0,
                  height: 1.0,
                ),
              ),
              // Tiny Orange Compass/Navigation Arrow inside the bowl of 'a'
              Positioned(
                bottom: fontSize * 0.16,
                right: fontSize * 0.16,
                child: SizedBox(
                  width: fontSize * 0.28,
                  height: fontSize * 0.28,
                  child: CustomPaint(
                    size: Size(fontSize * 0.28, fontSize * 0.28),
                    painter: _CompassArrowPainter(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Custom painter for the initial orange 'P' glyph in the wordmark
class _PasswalaGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF9426), Color(0xFFFF6B00), Color(0xFFFF4800)],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Stylized 'P' path
    final path = Path();
    path.moveTo(w * 0.22, h * 0.90);
    path.quadraticBezierTo(w * 0.16, h * 0.90, w * 0.16, h * 0.82);
    path.lineTo(w * 0.16, h * 0.24);
    path.quadraticBezierTo(w * 0.16, h * 0.10, w * 0.36, h * 0.10);
    path.lineTo(w * 0.62, h * 0.10);
    path.cubicTo(w * 0.96, h * 0.10, w * 0.96, h * 0.58, w * 0.62, h * 0.58);
    path.lineTo(w * 0.40, h * 0.58);
    // Lower curve into road
    path.quadraticBezierTo(w * 0.40, h * 0.78, w * 0.56, h * 0.86);
    path.quadraticBezierTo(w * 0.60, h * 0.90, w * 0.52, h * 0.92);
    path.quadraticBezierTo(w * 0.32, h * 0.92, w * 0.22, h * 0.90);
    path.close();

    // Inner counter cutout of 'P'
    final innerPath = Path();
    innerPath.moveTo(w * 0.38, h * 0.26);
    innerPath.lineTo(w * 0.58, h * 0.26);
    innerPath.cubicTo(
      w * 0.74,
      h * 0.26,
      w * 0.74,
      h * 0.44,
      w * 0.58,
      h * 0.44,
    );
    innerPath.lineTo(w * 0.38, h * 0.44);
    innerPath.close();

    final glyphPath = Path.combine(PathOperation.difference, path, innerPath);
    canvas.drawPath(glyphPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Orange navigation arrowhead pointing diagonally top-right inside the final 'a'
class _CompassArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final arrow = Path();
    // Tip pointing towards top-right
    arrow.moveTo(w * 0.88, h * 0.12);
    // Bottom-right wing
    arrow.lineTo(w * 0.88, h * 0.82);
    // Inner notch
    arrow.lineTo(w * 0.52, h * 0.52);
    // Bottom-left wing
    arrow.lineTo(w * 0.12, h * 0.88);
    arrow.close();

    canvas.drawPath(arrow, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tagline: "Near You • For Everything" with curved orange accent line
class PasswalaTagline extends StatelessWidget {
  final double fontSize;

  const PasswalaTagline({super.key, this.fontSize = 15});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Near You',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                letterSpacing: 0.6,
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            Text(
              'For Everything',
              style: GoogleFonts.poppins(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Subtle curved orange accent swoosh line
        SizedBox(
          width: 90,
          height: 8,
          child: CustomPaint(
            size: const Size(90, 8),
            painter: _AccentSwooshPainter(),
          ),
        ),
      ],
    );
  }
}

class _AccentSwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        AppColors.primary.withValues(alpha: 0.0),
        AppColors.primary,
        AppColors.primaryLight,
        AppColors.primary.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.25, 0.75, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final path = Path();
    path.moveTo(w * 0.05, h * 0.2);
    path.quadraticBezierTo(w * 0.50, h * 0.85, w * 0.95, h * 0.2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
