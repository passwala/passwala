import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/vendor_colors.dart';

/// The Passwala brand mark used across the vendor app: the same "P" pin as
/// the customer app, in white on an orange rounded square.
class PasswalaMark extends StatelessWidget {
  final double size;
  final bool shadow;

  /// White square with an orange "P" (for orange backgrounds).
  final bool inverted;

  const PasswalaMark({
    super.key,
    this.size = 56,
    this.shadow = true,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: inverted ? null : VendorColors.primaryGradient,
        color: inverted ? Colors.white : null,
        borderRadius: radius,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: (inverted ? Colors.black : VendorColors.primaryOrange)
                      .withValues(alpha: inverted ? 0.12 : 0.30),
                  blurRadius: size * 0.30,
                  offset: Offset(0, size * 0.10),
                ),
              ]
            : null,
      ),
      padding: EdgeInsets.all(size * 0.16),
      child: Image.asset(
        'assets/images/passwala_p_logo.png',
        color: inverted ? VendorColors.primaryOrange : Colors.white,
        colorBlendMode: BlendMode.srcIn,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => Icon(
          Icons.storefront_rounded,
          size: size * 0.5,
          color: inverted ? VendorColors.primaryOrange : Colors.white,
        ),
      ),
    );
  }
}

/// "Passwala" word with the orange "Business" pill under or beside it.
class PasswalaWordmark extends StatelessWidget {
  final double fontSize;
  final bool onOrange;
  final bool stacked;

  const PasswalaWordmark({
    super.key,
    this.fontSize = 26,
    this.onOrange = false,
    this.stacked = true,
  });

  @override
  Widget build(BuildContext context) {
    final word = Text(
      'Passwala',
      style: GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.05,
        color: onOrange ? Colors.white : VendorColors.primaryText,
      ),
    );
    final pill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.34,
        vertical: fontSize * 0.08,
      ),
      decoration: BoxDecoration(
        color: onOrange
            ? Colors.white.withValues(alpha: 0.22)
            : VendorColors.lightOrange,
        borderRadius: BorderRadius.circular(fontSize),
      ),
      child: Text(
        'BUSINESS',
        style: GoogleFonts.poppins(
          fontSize: fontSize * 0.36,
          fontWeight: FontWeight.w700,
          letterSpacing: fontSize * 0.08,
          color: onOrange ? Colors.white : VendorColors.primaryOrange,
        ),
      ),
    );
    return stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              word,
              SizedBox(height: fontSize * 0.22),
              pill,
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              word,
              SizedBox(width: fontSize * 0.3),
              pill,
            ],
          );
  }
}
