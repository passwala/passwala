import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/photo_picker.dart';

class BusinessLogoPlaceholder extends StatelessWidget {
  final String? logoPreview;
  final ValueChanged<String?> onLogoChanged;

  const BusinessLogoPlaceholder({
    super.key,
    this.logoPreview,
    required this.onLogoChanged,
  });

  Future<void> _pick(BuildContext context) async {
    final path = await pickVendorPhoto(context, title: 'Add business logo');
    if (path != null) onLogoChanged(path);
  }

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoPreview != null && logoPreview!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Business Logo / Store Emblem',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
            ),
            Text(
              'Optional',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: VendorColors.tertiaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasLogo
                    ? VendorColors.primaryOrange
                    : VendorColors.border,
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
                  clipBehavior: Clip.antiAlias,
                  child: hasLogo
                      ? LocalPhoto(path: logoPreview!, iconSize: 24)
                      : const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 26,
                          color: VendorColors.secondaryText,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasLogo ? 'Logo added' : 'Upload Business Logo',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        hasLogo
                            ? 'Tap to change'
                            : 'Take a photo or choose from gallery (square looks best)',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                hasLogo
                    ? IconButton(
                        tooltip: 'Remove logo',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626),
                          size: 20,
                        ),
                        onPressed: () => onLogoChanged(null),
                      )
                    : const Icon(
                        Icons.upload_file_rounded,
                        color: VendorColors.primaryOrange,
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
