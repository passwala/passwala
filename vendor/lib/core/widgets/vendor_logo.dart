import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/vendor_colors.dart';
import 'passwala_mark.dart';

enum VendorLogoVariant { stacked, horizontal, iconOnly }

class VendorLogo extends StatelessWidget {
  final double size;
  final VendorLogoVariant variant;
  final bool showTagline;
  final String? tagline;

  const VendorLogo({
    super.key,
    this.size = 56,
    this.variant = VendorLogoVariant.stacked,
    this.showTagline = false,
    this.tagline,
  });

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case VendorLogoVariant.iconOnly:
        return _buildIcon();
      case VendorLogoVariant.horizontal:
        return _buildHorizontal(context);
      case VendorLogoVariant.stacked:
        return _buildStacked(context);
    }
  }

  Widget _buildIcon() => PasswalaMark(size: size);

  Widget _buildHorizontal(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildIcon(),
        const SizedBox(width: 14),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Passwala',
                  style: GoogleFonts.poppins(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(width: 8),
                _buildVendorBadge(),
              ],
            ),
            if (showTagline) ...[
              const SizedBox(height: 2),
              Text(
                tagline ?? 'Grow Your Business. Reach More People.',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: VendorColors.secondaryText,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildStacked(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildIcon(),
        const SizedBox(height: 18),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Passwala',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(width: 10),
            _buildVendorBadge(),
          ],
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          Text(
            tagline ?? 'Grow Your Business. Reach More People.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVendorBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: VendorColors.lightOrange,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'BUSINESS',
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: VendorColors.primaryOrange,
        ),
      ),
    );
  }
}
