import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';

/// SCREEN 93 – BUSINESS PROFILE & PUBLIC LISTING PREVIEW
/// Demonstrates how the vendor's business entity, catalog identity, operating hours,
/// and contact points are rendered for customers on the Passwala consumer application.
class VendorBusinessProfilePreviewScreen extends StatelessWidget {
  final VendorRegistrationDraft draft;

  const VendorBusinessProfilePreviewScreen({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    final businessTitle = draft.businessDisplayName?.isNotEmpty == true
        ? draft.businessDisplayName!
        : (draft.businessName.isNotEmpty
              ? draft.businessName
              : 'Unspecified Business Name');

    final categoryLabel = draft.customBusinessCategory?.isNotEmpty == true
        ? draft.customBusinessCategory!
        : (draft.businessCategory.isNotEmpty
              ? draft.businessCategory
              : draft.vendorType.title);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'How customers see your shop',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: VendorColors.primaryText),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Preview Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1E6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD8BF)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.visibility_outlined,
                        size: 20,
                        color: Color(0xFFFF6B00),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Customer Storefront Perspective. This listing becomes publicly searchable once Admin verification is approved.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFC2410C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Cover Photo & Avatar Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: VendorColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Storefront Banner Placeholder
                      Container(
                        height: 140,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              VendorColors.primaryOrange,
                              VendorColors.secondaryOrange,
                              const Color(0xFFFFB067),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -20,
                              bottom: -20,
                              child: Icon(
                                draft.vendorType.icon,
                                size: 140,
                                color: Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Preview',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Business Identity Block
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Offset Logo
                            Transform.translate(
                              offset: const Offset(0, -28),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: VendorColors.border,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.08,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Icon(
                                        draft.vendorType.icon,
                                        size: 32,
                                        color: VendorColors.primaryOrange,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: draft
                                              .verificationStatus
                                              .backgroundColor,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: draft
                                                .verificationStatus
                                                .color
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              draft.verificationStatus.icon,
                                              size: 13,
                                              color: draft
                                                  .verificationStatus
                                                  .color,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              draft.verificationStatus.label,
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: draft
                                                    .verificationStatus
                                                    .color,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Transform.translate(
                              offset: const Offset(0, -12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    businessTitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: VendorColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    categoryLabel,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: VendorColors.primaryOrange,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    draft.businessDescription.isNotEmpty
                                        ? draft.businessDescription
                                        : 'No business description provided yet. Add an informative description in your registration details.',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color:
                                          draft.businessDescription.isNotEmpty
                                          ? VendorColors.secondaryText
                                          : VendorColors.secondaryText
                                                .withValues(alpha: 0.6),
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Location & Address Card
                _buildCardSection(
                  title: 'Location & Store Address',
                  icon: Icons.location_on_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.place_rounded,
                            size: 18,
                            color: VendorColors.primaryOrange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              draft.fullAddress.isNotEmpty
                                  ? draft.fullAddress
                                  : 'Address not configured',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: VendorColors.primaryText,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: VendorColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: VendorColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.map_outlined,
                              size: 16,
                              color: VendorColors.secondaryText,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pin: ${draft.mapLocationPreviewLabel}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: VendorColors.secondaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Working Hours
                _buildCardSection(
                  title: 'Operating Hours',
                  icon: Icons.access_time_rounded,
                  child: Column(
                    children: draft.weeklySchedule.map((schedule) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                schedule.dayName,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: VendorColors.primaryText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              schedule.isOpen
                                  ? '${schedule.openingTime} – ${schedule.closingTime}'
                                  : 'Closed',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: schedule.isOpen
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: schedule.isOpen
                                    ? VendorColors.primaryText
                                    : const Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Contact Details
                _buildCardSection(
                  title: 'Public Contact Details',
                  icon: Icons.call_outlined,
                  child: Column(
                    children: [
                      _buildContactRow(
                        icon: (!kIsWeb && Platform.isIOS)
                            ? Icons.smartphone_rounded
                            : Icons.phone_android_rounded,
                        label: 'Business Phone',
                        value: draft.businessContactMobile.isNotEmpty
                            ? '+91 ${draft.businessContactMobile}'
                            : (draft.ownerMobile.isNotEmpty
                                  ? '+91 ${draft.ownerMobile}'
                                  : '--'),
                      ),
                      _buildContactRow(
                        icon: Icons.email_outlined,
                        label: 'Support Email',
                        value: draft.businessContactEmail.isNotEmpty
                            ? draft.businessContactEmail
                            : (draft.ownerEmail.isNotEmpty
                                  ? draft.ownerEmail
                                  : '--'),
                      ),
                      if (draft.whatsappNumber?.isNotEmpty == true)
                        _buildContactRow(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'WhatsApp',
                          value: '+91 ${draft.whatsappNumber!}',
                        ),
                      if (draft.website?.isNotEmpty == true)
                        _buildContactRow(
                          icon: Icons.language_rounded,
                          label: 'Website',
                          value: draft.website!,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: VendorColors.primaryOrange),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: VendorColors.border),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: VendorColors.secondaryText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: VendorColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
