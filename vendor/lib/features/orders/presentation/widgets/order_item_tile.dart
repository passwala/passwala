import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_order.dart';

/// Reusable tile component for a single item within an order breakdown.
class OrderItemTile extends StatelessWidget {
  final VendorOrderItem item;
  final bool showCheckbox;
  final ValueChanged<bool?>? onCheckboxChanged;

  const OrderItemTile({
    super.key,
    required this.item,
    this.showCheckbox = false,
    this.onCheckboxChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showCheckbox) ...[
            Checkbox(
              value: item.isPrepared,
              activeColor: VendorColors.primaryOrange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: onCheckboxChanged,
            ),
            const SizedBox(width: 4),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: VendorColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${item.quantity}x',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.primaryText,
                  ),
                ),
                Text(
                  '₹${item.unitPrice.toStringAsFixed(2)} / ${item.unitLabel}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${item.totalPrice.toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
