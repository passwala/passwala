import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

/// Reusable mock product image selector with strictly fictional local samples.
/// No camera, gallery, local filesystem, or external permissions used.
class ProductImagePlaceholder extends StatelessWidget {
  final String? imageName;
  final ValueChanged<String?> onImageSelected;

  const ProductImagePlaceholder({
    super.key,
    required this.imageName,
    required this.onImageSelected,
  });

  static const List<String> _mockImageOptions = [
    'product_primary_shot.jpg',
    'catalog_front_view.png',
    'retail_pack_sample.jpg',
    'store_item_showcase.png',
  ];

  void _showMockImagePicker(BuildContext context) {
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
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.photo_library_outlined, color: VendorColors.primaryOrange, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Select Sample Photo (Mock Demo)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Simulated photo selection for UI catalog preview. No camera or device storage is accessed.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),
              ..._mockImageOptions.map((mockFile) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: VendorColors.lightOrange,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.image_outlined, color: VendorColors.primaryOrange, size: 22),
                  ),
                  title: Text(
                    mockFile,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  subtitle: Text(
                    'Sample simulated high-res product photo',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: VendorColors.secondaryText),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    onImageSelected(mockFile);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = imageName != null && imageName!.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: hasImage ? Colors.white : VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasImage ? VendorColors.primaryOrange.withValues(alpha: 0.4) : VendorColors.border,
          width: hasImage ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        children: [
          if (hasImage) ...[
            Container(
              height: 110,
              width: double.infinity,
              decoration: BoxDecoration(
                color: VendorColors.lightOrange.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: VendorColors.borderSubtle),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.image_rounded, size: 38, color: VendorColors.primaryOrange),
                  const SizedBox(height: 6),
                  Text(
                    imageName!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Simulated Mock Photo (Draft Preview)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showMockImagePicker(context),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Replace'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: VendorColors.primaryOrange,
                    side: const BorderSide(color: VendorColors.primaryOrange),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => onImageSelected(null),
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  label: const Text('Remove'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFFCA5A5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ] else ...[
            InkWell(
              onTap: () => _showMockImagePicker(context),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 28,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Attach Sample Product Image (Demo)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select mock photo from simulated presets',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
