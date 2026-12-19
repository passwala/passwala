import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/vendor_colors.dart';

/// Small, calm note strip (soft orange on white) used for "not live yet"
/// and other short info messages.
class VendorNotice extends StatelessWidget {
  final String message;
  final IconData icon;
  final Widget? trailing;
  final EdgeInsetsGeometry margin;

  const VendorNotice({
    super.key,
    required this.message,
    this.icon = Icons.schedule_rounded,
    this.trailing,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      decoration: BoxDecoration(
        color: VendorColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VendorColors.lightOrange),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: VendorColors.lightOrange,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: VendorColors.primaryOrange),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                height: 1.35,
                color: VendorColors.primaryText,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
