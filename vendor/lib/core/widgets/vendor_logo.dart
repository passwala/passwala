import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/vendor_colors.dart';

enum VendorLogoVariant {
  stacked,
  horizontal,
  iconOnly,
}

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

  Widget _buildIcon() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B00).withValues(alpha: 0.15),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset(
          'assets/icon/passwala_vendor_icon.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.store_mall_directory_rounded,
                size: size * 0.5,
                color: VendorColors.primaryOrange,
              ),
            );
          },
        ),
      ),
    );
  }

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
                  style: GoogleFonts.plusJakartaSans(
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
                style: GoogleFonts.plusJakartaSans(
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
              style: GoogleFonts.plusJakartaSans(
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
            style: GoogleFonts.plusJakartaSans(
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: VendorColors.lightOrange,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: VendorColors.primaryOrange.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Text(
        'VENDOR',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: VendorColors.primaryOrange,
        ),
      ),
    );
  }
}
