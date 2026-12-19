import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class VendorRegistrationProgress extends StatelessWidget {
  final int currentStep; // 1 to 10
  final int totalSteps;

  const VendorRegistrationProgress({
    super.key,
    required this.currentStep,
    this.totalSteps = 10,
  });

  String _getStepLabel(int step) {
    switch (step) {
      case 1:
        return 'Business Type';
      case 2:
        return 'Category';
      case 3:
        return 'Owner Details';
      case 4:
        return 'Business Info';
      case 5:
        return 'Contact Info';
      case 6:
        return 'Address';
      case 7:
        return 'Map Location';
      case 8:
        return 'Working Hours';
      case 9:
        return 'Service Area';
      case 10:
        return 'Setup Review';
      default:
        return 'Step $step';
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (currentStep / totalSteps).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'STEP $currentStep OF $totalSteps: ${_getStepLabel(currentStep).toUpperCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: VendorColors.primaryOrange,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(progress * 100).toInt()}% Complete',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: VendorColors.secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: VendorColors.borderSubtle,
            valueColor: const AlwaysStoppedAnimation<Color>(
              VendorColors.primaryOrange,
            ),
          ),
        ),
      ],
    );
  }
}
