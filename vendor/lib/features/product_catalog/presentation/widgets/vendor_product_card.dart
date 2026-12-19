import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_product_draft.dart';
import 'product_status_badge.dart';

/// Reusable product card for the catalog listing.
class VendorProductCard extends StatelessWidget {
  final VendorProductDraft product;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const VendorProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercentage;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Thumbnail Placeholder
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VendorColors.borderSubtle),
                  ),
                  child: product.imagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12 - 1),
                          child: LocalPhoto(
                            path: product.imagePath!,
                            iconSize: 28,
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 28,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                ),
                const SizedBox(width: 14),

                // Details Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              product.productName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ProductStatusBadge(status: product.draftStatus),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        product.brandName != null &&
                                product.brandName!.isNotEmpty
                            ? '${product.brandName} • ${product.categoryName}'
                            : product.categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Price and Unit
                      Row(
                        children: [
                          Text(
                            '₹${product.sellingPrice.toStringAsFixed(product.sellingPrice.truncateToDouble() == product.sellingPrice ? 0 : 2)}',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: VendorColors.primaryText,
                            ),
                          ),
                          Text(
                            ' / ${product.unit.label}',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: VendorColors.secondaryText,
                            ),
                          ),
                          if (product.mrp != null &&
                              product.mrp! > product.sellingPrice) ...[
                            const SizedBox(width: 8),
                            Text(
                              '₹${product.mrp!.toStringAsFixed(product.mrp!.truncateToDouble() == product.mrp! ? 0 : 2)}',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: VendorColors.secondaryText,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          if (discount != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${discount.toStringAsFixed(0)}% OFF',
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF16A34A),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),

                // Edit Button
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: VendorColors.primaryOrange,
                  ),
                  tooltip: 'Edit Draft',
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
