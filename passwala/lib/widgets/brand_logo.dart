import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  final bool isWhite;
  final bool showTagline;
  final bool horizontal;

  const BrandLogo({
    super.key,
    this.size = 80,
    this.isWhite = false,
    this.showTagline = true,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    // Standalone vector 'P' location-pin glyph (NO square tile background!)
    final glyphWidget = SizedBox(
      width: size,
      height: size * 1.12,
      child: CustomPaint(
        size: Size(size, size * 1.12),
        painter: _PasswalaPinPainter(isWhite: isWhite),
      ),
    );

    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          glyphWidget,
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Passwala',
                style: GoogleFonts.poppins(
                  fontSize: size * 0.48,
                  fontWeight: FontWeight.w900,
                  color: isWhite ? Colors.white : const Color(0xFF1E2229),
                  letterSpacing: -0.6,
                  height: 1.05,
                ),
              ),
              if (showTagline) ...[
                const SizedBox(height: 3),
                _buildTagline(isWhite, fontSize: size * 0.22),
              ],
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        glyphWidget,
        const SizedBox(height: 14),
        Text(
          'Passwala',
          style: GoogleFonts.poppins(
            fontSize: size * 0.44,
            fontWeight: FontWeight.w900,
            color: isWhite ? Colors.white : const Color(0xFF1E2229),
            letterSpacing: -0.6,
            height: 1.05,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 6),
          _buildTagline(isWhite, fontSize: 13),
        ],
      ],
    );
  }

  Widget _buildTagline(bool isWhite, {required double fontSize}) {
    final textColor = isWhite
        ? Colors.white.withValues(alpha: 0.95)
        : const Color(0xFF6B6B6B);
    final dotColor = isWhite ? Colors.white : AppColors.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Near You',
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: 4,
          height: 4,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        Text(
          'For Everything',
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class _PasswalaPinPainter extends CustomPainter {
  final bool isWhite;

  _PasswalaPinPainter({required this.isWhite});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer Pin / 'P' Shape with smooth gradients
    final pinPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isWhite
            ? [Colors.white, const Color(0xFFFFF7ED)]
            : [const Color(0xFFFF6B00), const Color(0xFFFF4800)],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Drop Shadow for 3D effect
    final shadowPaint = Paint()
      ..color = (isWhite ? Colors.black : AppColors.primary).withValues(
        alpha: 0.22,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final outerPath = Path();
    // Start at top-left rounded corner
    outerPath.moveTo(w * 0.16, h * 0.18);
    outerPath.quadraticBezierTo(w * 0.16, h * 0.04, w * 0.38, h * 0.04);
    // Across the top to loop
    outerPath.lineTo(w * 0.62, h * 0.04);
    // Outer loop curve of 'P' / Pin Head
    outerPath.cubicTo(
      w * 0.98,
      h * 0.04,
      w * 0.98,
      h * 0.54,
      w * 0.62,
      h * 0.54,
    );
    // Inner neck
    outerPath.lineTo(w * 0.40, h * 0.54);
    // Curve down into stem / road
    outerPath.cubicTo(
      w * 0.40,
      h * 0.72,
      w * 0.32,
      h * 0.88,
      w * 0.22,
      h * 0.96,
    );
    outerPath.quadraticBezierTo(w * 0.16, h * 0.99, w * 0.16, h * 0.92);
    // Straight up the left edge
    outerPath.lineTo(w * 0.16, h * 0.18);
    outerPath.close();

    // Draw shadow then outer path
    canvas.drawPath(outerPath.shift(const Offset(0, 4)), shadowPaint);
    canvas.drawPath(outerPath, pinPaint);

    // Inner White Pin Hole inside the loop
    final holeCenter = Offset(w * 0.54, h * 0.28);
    final holeRadius = w * 0.15;
    final holePaint = Paint()
      ..color = isWhite ? AppColors.primary : Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Inner subtle shadow inside hole
    canvas.drawCircle(holeCenter, holeRadius, holePaint);

    // Curved Highway Road running down through the stem
    final roadPaint = Paint()
      ..color = isWhite
          ? AppColors.primary.withValues(alpha: 0.9)
          : const Color(0xFFFFF5EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.14
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final roadPath = Path();
    roadPath.moveTo(w * 0.50, h * 0.46);
    roadPath.cubicTo(
      w * 0.44,
      h * 0.62,
      w * 0.34,
      h * 0.78,
      w * 0.22,
      h * 0.92,
    );
    canvas.drawPath(roadPath, roadPaint);

    // Yellow / Orange / White Dashed Center Line on Road
    final dashPaint = Paint()
      ..color = isWhite ? Colors.white : const Color(0xFFFF7A00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final dashPath = Path();
    dashPath.moveTo(w * 0.44, h * 0.54);
    dashPath.cubicTo(
      w * 0.38,
      h * 0.68,
      w * 0.30,
      h * 0.80,
      w * 0.23,
      h * 0.90,
    );
    canvas.drawPath(dashPath, dashPaint);
  }

  @override
  bool shouldRepaint(covariant _PasswalaPinPainter oldDelegate) =>
      oldDelegate.isWhite != isWhite;
}
