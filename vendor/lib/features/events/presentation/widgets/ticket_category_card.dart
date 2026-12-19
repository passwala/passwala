import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_event_draft.dart';

class TicketCategoryCard extends StatelessWidget {
  final VendorTicketCategoryDraft category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TicketCategoryCard({
    super.key,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  category.categoryName,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  category.price == 0
                      ? 'Free Entry'
                      : '₹${category.price.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryOrange,
                  ),
                ),
              ),
            ],
          ),
          if (category.description != null &&
              category.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              category.description!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (category.capacity != null) ...[
                const Icon(
                  Icons.people_outline_rounded,
                  size: 13,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 4),
                Text(
                  'Cap: ${category.capacity} passes',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (category.perCustomerLimit != null) ...[
                const Icon(
                  Icons.pin_outlined,
                  size: 13,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 4),
                Text(
                  'Max ${category.perCustomerLimit}/person',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: VendorColors.secondaryText,
                  ),
                ),
              ],
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 16),
                color: VendorColors.secondaryText,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onEdit,
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                color: const Color(0xFFDC2626),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
