import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// PasswalaLogo – Central reusable logo widget
///
/// Displays the official Passwala brand logo image:
///   - [size]: controls the logo image height (default 100)
///   - [showName]: shows "Passwala" text name below/beside logo (default true)
///   - [showTagline]: shows "Near You • For Everything" tagline (default false)
///   - [isHeader]: compact horizontal mode for screen headers (small P logo + name + tagline)
///   - [isWhite]: placeholder for white variant flag (uses white text when true)
class PasswalaLogo extends StatelessWidget {
  final double size;
  final bool showName;
  final bool showTagline;
  final bool isHeader;
  final bool isWhite;

  const PasswalaLogo({
    super.key,
    this.size = 100,
    this.showName = true,
    this.showTagline = false,
    this.isHeader = false,
    this.isWhite = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isHeader) {
      return _buildHeaderMode();
    }
    return _buildStandardMode();
  }

  /// Compact horizontal mode: small P-logo image + "Passwala" text + tagline dot
  /// Used in onboarding, get-started, login, register, verify headers
  Widget _buildHeaderMode() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Small P logo image
          Image.asset(
            'assets/images/passwala_p_logo.png',
            height: 26,
            width: 26,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => SizedBox(
              width: 26,
              height: 26,
              child: CustomPaint(painter: _FallbackPPainter()),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            'Passwala',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: isWhite ? Colors.white : AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 7),
            width: 3.5,
            height: 3.5,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          Text(
            'Near You • For Everything',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isWhite
                  ? Colors.white.withValues(alpha: 0.85)
                  : AppColors.textSecondary,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  /// Standard centered mode: large logo image + optional name + optional tagline
  /// Used in splash screen and get-started hero
  Widget _buildStandardMode() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/passwala_logo.png',
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => SizedBox(
            width: size * 0.85,
            height: size,
            child: CustomPaint(painter: _FallbackPPainter()),
          ),
        ),
        if (showName) ...[
          const SizedBox(height: 8),
          Text(
            'Passwala',
            style: GoogleFonts.poppins(
              fontSize: size * 0.28,
              fontWeight: FontWeight.w800,
              color: isWhite ? Colors.white : AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
        if (showTagline) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Near You',
                style: GoogleFonts.poppins(
                  fontSize: size * 0.13,
                  fontWeight: FontWeight.w600,
                  color: isWhite ? Colors.white70 : AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Container(
                  width: 3.5,
                  height: 3.5,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Text(
                'For Everything',
                style: GoogleFonts.poppins(
                  fontSize: size * 0.13,
                  fontWeight: FontWeight.w600,
                  color: isWhite ? Colors.white70 : AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Fallback P glyph if image asset is missing
class _FallbackPPainter extends CustomPainter {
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
