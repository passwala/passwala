import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';

/// Reusable banner displayed across all vendor dashboard screens to indicate
/// that the current session is strictly in Read-Only Preview mode pending Admin approval.
class DashboardPreviewBanner extends StatelessWidget {
  final VendorVerificationStatus status;
  final VoidCallback? onBannerTap;

  const DashboardPreviewBanner({
    super.key,
    required this.status,
    this.onBannerTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), // Warm amber background
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFDE68A),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.visibility_rounded,
              size: 16,
              color: Color(0xFFD97706),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'READ-ONLY PREVIEW',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: const Color(0xFFB45309),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        status.label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: status.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Dashboard Preview – Complete verification and wait for Passwala Admin approval to activate business operations.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF92400E),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (onBannerTap != null) ...[
            const SizedBox(width: 6),
            IconButton(
              icon: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: Color(0xFFB45309),
              ),
              onPressed: onBannerTap,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }
}
