import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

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
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: VendorColors.lightOrange,
                shape: BoxShape.circle,
                border: Border.all(color: VendorColors.border),
              ),
              child: Icon(
                icon,
                size: 34,
                color: VendorColors.primaryOrange,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: VendorColors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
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
