import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';

class BusinessContactPreview extends StatelessWidget {
  final String businessName;
  final String category;
  final String businessMobile;
  final String businessEmail;
  final String? whatsapp;
  final String? website;
  final String? instagram;

  const BusinessContactPreview({
    super.key,
    required this.businessName,
    required this.category,
    required this.businessMobile,
    required this.businessEmail,
    this.whatsapp,
    this.website,
    this.instagram,
  });

  @override
  Widget build(BuildContext context) {
    final displayTitle = businessName.isNotEmpty
        ? businessName
        : 'Your Business Name';
    final displayPhone = businessMobile.isNotEmpty
        ? '+91 $businessMobile'
        : 'Mobile not added';
    final displayEmail = businessEmail.isNotEmpty
        ? businessEmail
        : 'contact@business.com';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: VendorColors.primaryOrange.withValues(alpha: 0.35),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: VendorColors.primaryOrange.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: VendorColors.lightOrange,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: VendorColors.primaryOrange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Customer View',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryOrange,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    category.isNotEmpty ? category : 'Storefront',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: VendorColors.primaryText,
                  ),
                ),
                const SizedBox(height: 12),

                // Contact entries
                _buildContactRow(
                  icon: Icons.phone_rounded,
                  iconColor: VendorColors.primaryOrange,
                  label: displayPhone,
                ),
                const SizedBox(height: 8),
                _buildContactRow(
                  icon: Icons.mail_outline_rounded,
                  iconColor: const Color(0xFFFF6B00),
                  label: displayEmail,
                ),

                if (whatsapp != null && whatsapp!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildContactRow(
                    icon: Icons.chat_rounded,
                    iconColor: const Color(0xFF059669),
                    label: 'WhatsApp: +91 $whatsapp',
                  ),
                ],

                if (website != null && website!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildContactRow(
                    icon: Icons.language_rounded,
                    iconColor: const Color(0xFFEA580C),
                    label: website!,
                  ),
                ],

                if (instagram != null && instagram!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildContactRow(
                    icon: Icons.camera_alt_outlined,
                    iconColor: const Color(0xFFEA580C),
                    label: '@${instagram!.replaceAll('@', '')}',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: VendorColors.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}
