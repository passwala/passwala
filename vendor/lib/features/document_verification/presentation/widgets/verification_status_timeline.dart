import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';

class VerificationStatusTimeline extends StatelessWidget {
  final VendorVerificationStatus status;

  const VerificationStatusTimeline({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VendorColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verification Stage Tracker',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          _buildTimelineStep(
            index: '1',
            title: 'Application & Setup Submitted',
            time: 'Completed',
            isDone: true,
            isCurrent: false,
            isLast: false,
          ),
          _buildTimelineStep(
            index: '2',
            title: 'Document & Identity Check',
            time:
                status == VendorVerificationStatus.underReview ||
                    status == VendorVerificationStatus.submitted
                ? 'Under Review'
                : status == VendorVerificationStatus.approved
                ? 'Verified'
                : 'Pending Review',
            isDone: status == VendorVerificationStatus.approved,
            isCurrent:
                status == VendorVerificationStatus.underReview ||
                status == VendorVerificationStatus.submitted,
            isLast: false,
          ),
          _buildTimelineStep(
            index: '3',
            title: 'Payout & Settlement Setup',
            time: 'Later Setup / Pending Integration',
            isDone: false,
            isCurrent: false,
            isLast: false,
          ),
          _buildTimelineStep(
            index: '4',
            title: 'Admin Activation & Store Live',
            time: status == VendorVerificationStatus.approved
                ? 'Approved'
                : 'Awaiting Admin Approval',
            isDone: false,
            isCurrent: false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required String index,
    required String title,
    required String time,
    required bool isDone,
    required bool isCurrent,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? VendorColors.success
                    : isCurrent
                    ? VendorColors.primaryOrange
                    : VendorColors.surfaceSubtle,
                border: Border.all(
                  color: isDone
                      ? VendorColors.success
                      : isCurrent
                      ? VendorColors.primaryOrange
                      : VendorColors.border,
                ),
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : Text(
                        index,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isCurrent
                              ? Colors.white
                              : VendorColors.secondaryText,
                        ),
                      ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: isDone ? VendorColors.success : VendorColors.border,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isCurrent || isDone
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: isCurrent || isDone
                        ? VendorColors.primaryText
                        : VendorColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: isDone
                        ? VendorColors.success
                        : isCurrent
                        ? VendorColors.primaryOrange
                        : VendorColors.tertiaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
