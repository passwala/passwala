import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/passwala_mark.dart';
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
          VendorLogo(size: logoSize, variant: VendorLogoVariant.horizontal),
          const SizedBox(height: 20),
        ],
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: VendorColors.primaryText,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: GoogleFonts.poppins(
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

/// Orange badge with an icon and a small Passwala mark, shown above the
/// heading on the login screens.
class AuthHeroIcon extends StatelessWidget {
  final IconData icon;

  const AuthHeroIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 72,
      child: Stack(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: VendorColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: VendorColors.primaryOrange.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const Positioned(
            right: 0,
            bottom: 0,
            child: PasswalaMark(size: 28, inverted: true),
          ),
        ],
      ),
    );
  }
}
