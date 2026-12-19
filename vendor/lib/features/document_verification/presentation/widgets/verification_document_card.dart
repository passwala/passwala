import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class VerificationDocumentCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isRequired;
  final String? badgeLabel;
  final bool isCompleted;
  final String? statusLabel;
  final VoidCallback onTap;

  const VerificationDocumentCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.isRequired = true,
    this.badgeLabel,
    required this.isCompleted,
    this.statusLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? VendorColors.success.withValues(alpha: 0.4)
              : VendorColors.border,
          width: isCompleted ? 1.4 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? VendorColors.successLight
                        : VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isCompleted
                        ? VendorColors.success
                        : VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: GoogleFonts.poppins(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badgeLabel == 'Later Setup'
                                  ? const Color(0xFFFFF1E6)
                                  : isRequired
                                  ? const Color(0xFFFEF2F2)
                                  : VendorColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeLabel ??
                                  (isRequired ? 'Required' : 'Optional'),
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: badgeLabel == 'Later Setup'
                                    ? const Color(0xFFFF6B00)
                                    : isRequired
                                    ? const Color(0xFFDC2626)
                                    : VendorColors.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: VendorColors.secondaryText,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.pending_actions_rounded,
                            size: 14,
                            color: isCompleted
                                ? VendorColors.success
                                : VendorColors.primaryOrange,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            statusLabel ??
                                (isCompleted ? 'Added' : 'Pending Upload'),
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isCompleted
                                  ? VendorColors.success
                                  : VendorColors.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: VendorColors.secondaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
