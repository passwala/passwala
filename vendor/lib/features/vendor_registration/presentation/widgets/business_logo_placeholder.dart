import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class BusinessLogoPlaceholder extends StatelessWidget {
  final String? logoPreview;
  final ValueChanged<String?> onLogoChanged;

  const BusinessLogoPlaceholder({
    super.key,
    this.logoPreview,
    required this.onLogoChanged,
  });

  void _showMockPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: VendorColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Select Business Logo (Preview)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose a sample brand emblem for UI demonstration:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOption(
                    ctx,
                    label: 'Store Crest',
                    icon: Icons.storefront_rounded,
                    color: VendorColors.primaryOrange,
                    value: 'crest',
                  ),
                  _buildOption(
                    ctx,
                    label: 'Service Star',
                    icon: Icons.star_rounded,
                    color: const Color(0xFF059669),
                    value: 'star',
                  ),
                  _buildOption(
                    ctx,
                    label: 'Event Ticket',
                    icon: Icons.confirmation_number_rounded,
                    color: const Color(0xFF7C3AED),
                    value: 'ticket',
                  ),
                  _buildOption(
                    ctx,
                    label: 'Remove',
                    icon: Icons.delete_outline_rounded,
                    color: const Color(0xFFDC2626),
                    value: null,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOption(
    BuildContext ctx, {
    required String label,
    required IconData icon,
    required Color color,
    required String? value,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(ctx);
        onLogoChanged(value);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: VendorColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPreviewIcon(String? preview) {
    switch (preview) {
      case 'crest':
        return Icons.storefront_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'ticket':
        return Icons.confirmation_number_rounded;
      default:
        return Icons.add_photo_alternate_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoPreview != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Business Logo / Store Emblem',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: VendorColors.primaryText,
              ),
            ),
            Text(
              'Optional',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: VendorColors.tertiaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showMockPicker(context),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasLogo ? VendorColors.primaryOrange : VendorColors.border,
                width: hasLogo ? 1.6 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: hasLogo
                        ? VendorColors.lightOrange
                        : VendorColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getPreviewIcon(logoPreview),
                    size: 26,
                    color: hasLogo
                        ? VendorColors.primaryOrange
                        : VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasLogo ? 'Brand Emblem Selected (Mock)' : 'Upload Business Logo',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        hasLogo
                            ? 'Tap to change or remove emblem'
                            : 'PNG or JPG, up to 5MB (Square 1:1 ratio recommended)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  hasLogo ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                  color: hasLogo ? VendorColors.success : VendorColors.primaryOrange,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
