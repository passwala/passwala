import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/empty_illustration.dart';

/// Meaningful empty state explaining that customer orders will populate upon backend integration.
class OrderEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const OrderEmptyState({
    super.key,
    this.title = 'No Orders Yet',
    this.message =
        'Customer orders placed through the Passwala Customer App will appear here once your business profile is reviewed and live backend synchronization is active.',
    this.icon = Icons.shopping_bag_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyIllustration(
              icon: icon,
              accents: const [
                Icons.notifications_active_rounded,
                Icons.delivery_dining_rounded,
                Icons.currency_rupee_rounded,
                Icons.receipt_long_rounded,
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: VendorColors.secondaryText,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
