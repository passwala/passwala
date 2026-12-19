import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

/// Reusable pricing display card with dynamic discount percentage preview.
class ProductPriceCard extends StatelessWidget {
  final double sellingPrice;
  final double? mrp;
  final String unitLabel;

  const ProductPriceCard({
    super.key,
    required this.sellingPrice,
    this.mrp,
    this.unitLabel = 'Piece',
  });

  @override
  Widget build(BuildContext context) {
    double? discountPercentage;
    if (mrp != null && mrp! > sellingPrice && mrp! > 0) {
      discountPercentage = ((mrp! - sellingPrice) / mrp!) * 100;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Pricing Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (discountPercentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${discountPercentage.toStringAsFixed(0)}% DISCOUNT',
                    style: GoogleFonts.poppins(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Price',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${sellingPrice.toStringAsFixed(sellingPrice.truncateToDouble() == sellingPrice ? 0 : 2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  Text(
                    'Per $unitLabel',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ),
              if (mrp != null && mrp! > 0) ...[
                const SizedBox(width: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Maximum Retail Price (MRP)',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹${mrp!.toStringAsFixed(mrp!.truncateToDouble() == mrp! ? 0 : 2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.secondaryText,
                        decoration: mrp! > sellingPrice
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      'Standard MRP',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
