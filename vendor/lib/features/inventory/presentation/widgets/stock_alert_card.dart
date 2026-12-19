import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../product_catalog/data/models/vendor_product_draft.dart';
import 'stock_status_badge.dart';

/// Reusable alert card for Screen 40 Stock Alerts center.
class StockAlertCard extends StatelessWidget {
  final VendorProductDraft product;
  final VoidCallback onAdjust;

  const StockAlertCard({
    super.key,
    required this.product,
    required this.onAdjust,
  });

  @override
  Widget build(BuildContext context) {
    String alertMessage;
    IconData alertIcon;
    Color alertColor;

    switch (product.stockStatus) {
      case StockStatus.outOfStock:
        alertMessage =
            'Critical: Stock quantity is 0. Customers cannot place orders for this item once live.';
        alertIcon = Icons.error_outline_rounded;
        alertColor = const Color(0xFFDC2626);
        break;
      case StockStatus.lowStock:
        alertMessage =
            'Warning: Stock (${product.stockQuantity}) has fallen below reorder threshold (${product.reorderThreshold}).';
        alertIcon = Icons.warning_amber_rounded;
        alertColor = const Color(0xFFD97706);
        break;
      case StockStatus.notConfigured:
        alertMessage =
            'Notice: Product stock has not been configured. Set initial stock to begin tracking.';
        alertIcon = Icons.help_outline_rounded;
        alertColor = const Color(0xFF6B7280);
        break;
      case StockStatus.inStock:
        alertMessage = 'Healthy: Sufficient stock available.';
        alertIcon = Icons.check_circle_outline_rounded;
        alertColor = const Color(0xFF059669);
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: alertColor.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(alertIcon, size: 20, color: alertColor),
              const SizedBox(width: 8),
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
              StockStatusBadge(status: product.stockStatus),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alertMessage,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: VendorColors.secondaryText,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  product.isStockConfigured
                      ? 'Current: ${product.stockQuantity} ${product.unit.label}'
                      : 'Initial Stock: Not Configured',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onAdjust,
                icon: const Icon(Icons.edit_note_rounded, size: 16),
                label: const Text('Manage Stock'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: VendorColors.primaryOrange,
                  side: const BorderSide(color: VendorColors.primaryOrange),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
