import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/vendor_logo.dart';

class VendorAuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showLogo;
  final double logoSize;
  final CrossAxisAlignment crossAxisAlignment;

  const VendorAuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showLogo = true,
    this.logoSize = 48,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLogo) ...[
          VendorLogo(
            size: logoSize,
            variant: VendorLogoVariant.horizontal,
          ),
          const SizedBox(height: 20),
        ],
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: VendorColors.primaryText,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: VendorColors.secondaryText,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
