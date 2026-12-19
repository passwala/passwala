import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class VerificationProgressHeader extends StatelessWidget {
  final int currentStep; // 1 to 4
  final int totalSteps;

  const VerificationProgressHeader({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
  });

  String _getStepLabel(int step) {
    switch (step) {
      case 1:
        return 'Checklist';
      case 2:
        return 'Business Proof';
      case 3:
        return 'Identity Proof';
      case 4:
        return 'Payout Setup';
      default:
        return 'Verification';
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
                'VERIFICATION • STEP $currentStep OF $totalSteps: ${_getStepLabel(currentStep).toUpperCase()}',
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
              '${(progress * 100).toInt()}%',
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
