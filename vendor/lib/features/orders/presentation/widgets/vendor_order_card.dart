import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_order.dart';
import 'order_status_badge.dart';

/// Card component to represent a genuine order record in lists.
class VendorOrderCard extends StatelessWidget {
  final VendorOrder order;
  final VoidCallback onTap;

  const VendorOrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: VendorColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          order.fulfillmentMethod.icon,
                          size: 16,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '#${order.id}',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                order.customerName,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${order.totalItemCount} items • ${order.fulfillmentMethod.label}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: VendorColors.secondaryText,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: VendorColors.borderSubtle),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '₹${order.totalAmount.toStringAsFixed(2)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: VendorColors.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Text(
                        'View Details',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 12,
                        color: VendorColors.primaryOrange,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
