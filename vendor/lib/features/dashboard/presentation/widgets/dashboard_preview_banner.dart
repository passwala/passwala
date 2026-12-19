import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/widgets/vendor_notice.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';

/// Note shown on dashboards until the business is approved.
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
    final notice = VendorNotice(
      margin: const EdgeInsets.only(bottom: 16),
      icon: Icons.verified_user_outlined,
      message: 'Finish verification to start taking orders.',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: status.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status.label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: status.color,
          ),
        ),
      ),
    );
    if (onBannerTap == null) return notice;
    return GestureDetector(onTap: onBannerTap, child: notice);
  }
}
