import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../data/models/vendor_transaction.dart';
import 'transaction_status_badge.dart';

class TransactionCard extends StatelessWidget {
  final VendorTransaction transaction;
  final VoidCallback onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final d = transaction.timestamp;
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    final isCredit = transaction.type.isCredit;
    final amountSign = isCredit ? '+' : '-';
    final amountColor = isCredit
        ? VendorColors.success
        : const Color(0xFFDC2626);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isCredit
                        ? VendorColors.success.withValues(alpha: 0.1)
                        : VendorColors.primaryOrange.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    transaction.type.icon,
                    size: 16,
                    color: isCredit
                        ? VendorColors.success
                        : VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.type.label,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ref: ${transaction.referenceId}',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$amountSign₹${transaction.amount.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: amountColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TransactionStatusBadge(status: transaction.status),
                  ],
                ),
              ],
            ),
            const Divider(height: 20, color: VendorColors.borderSubtle),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 13,
                  color: VendorColors.secondaryText,
                ),
                const SizedBox(width: 4),
                Text(
                  dateStr,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: VendorColors.secondaryText,
                  ),
                ),
                if (transaction.relatedReference != null) ...[
                  const Spacer(),
                  Text(
                    'Order/Job: ${transaction.relatedReference}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
