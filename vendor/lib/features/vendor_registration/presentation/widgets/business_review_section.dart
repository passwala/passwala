import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class BusinessReviewSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onEdit;
  final List<Widget> children;
  final bool isIncomplete;

  const BusinessReviewSection({
    super.key,
    required this.title,
    required this.icon,
    required this.onEdit,
    required this.children,
    this.isIncomplete = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isIncomplete ? const Color(0xFFDC2626) : VendorColors.border,
          width: isIncomplete ? 1.6 : 1.2,
        ),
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
          // Header with Edit action
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: VendorColors.lightOrange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: VendorColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 14,
                    color: VendorColors.primaryOrange,
                  ),
                  label: Text(
                    'Edit',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryOrange,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: VendorColors.borderSubtle),

          // Content body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessReviewRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? customValue;

  const BusinessReviewRow({
    super.key,
    required this.label,
    this.value = '',
    this.customValue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                customValue ??
                Text(
                  value.isNotEmpty ? value : '—',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: VendorColors.primaryText,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
