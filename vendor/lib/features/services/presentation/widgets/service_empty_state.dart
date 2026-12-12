import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/primary_button.dart';

/// Meaningful empty state when no services have been drafted.
class ServiceEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onAddService;

  const ServiceEmptyState({
    super.key,
    this.title = 'No Services Listed Yet',
    this.message =
        'Start building your service menu. Define the repair, maintenance, or home trade services you offer to local clients.',
    required this.onAddService,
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
              child: const Icon(
                Icons.design_services_outlined,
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
            const SizedBox(height: 22),
            SizedBox(
              width: 200,
              child: PrimaryButton(
                text: 'Add Your First Service',
                onPressed: onAddService,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
