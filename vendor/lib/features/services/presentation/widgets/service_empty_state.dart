import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/widgets/empty_illustration.dart';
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
            EmptyIllustration(
              icon: Icons.design_services_rounded,
              size: 130,
              accents: const [Icons.handyman_rounded, Icons.schedule_rounded],
            ),
            const SizedBox(height: 18),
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
