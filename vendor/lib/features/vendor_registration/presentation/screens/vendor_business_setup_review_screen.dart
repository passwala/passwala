import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/business_review_section.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_business_address_screen.dart';
import 'vendor_business_information_screen.dart';
import 'vendor_contact_information_screen.dart';
import 'vendor_map_location_screen.dart';
import 'vendor_owner_details_screen.dart';
import 'vendor_service_area_screen.dart';
import 'vendor_type_screen.dart';
import 'vendor_working_hours_screen.dart';
import '../../../document_verification/presentation/screens/vendor_document_checklist_screen.dart';

/// SCREEN 20 – BUSINESS SETUP REVIEW SCREEN
/// Comprehensive 6-section summary of all configured business attributes before document KYC.
class VendorBusinessSetupReviewScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorBusinessSetupReviewScreen({super.key, required this.draft});

  @override
  State<VendorBusinessSetupReviewScreen> createState() =>
      _VendorBusinessSetupReviewScreenState();
}

class _VendorBusinessSetupReviewScreenState
    extends State<VendorBusinessSetupReviewScreen> {
  late VendorRegistrationDraft _currentDraft;

  @override
  void initState() {
    super.initState();
    _currentDraft = widget.draft;
  }

  String _maskPhone(String phone) {
    final raw = phone.replaceAll(RegExp(r'\D'), '');
    if (raw.length == 10) {
      return '+91 ${raw.substring(0, 2)}*** ***${raw.substring(8)}';
    }
    return '+91 $phone';
  }

  String _maskEmail(String email) {
    if (!email.contains('@')) return email;
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];
    final maskedName = name.length > 2
        ? '${name[0]}***${name[name.length - 1]}'
        : '$name*';
    return '$maskedName@$domain';
  }

  Future<void> _navigateToScreen(Widget screen) async {
    final result = await Navigator.of(context).push<VendorRegistrationDraft>(
      MaterialPageRoute(builder: (context) => screen),
    );
    if (result != null && mounted) {
      setState(() => _currentDraft = result);
    }
  }

  void _continueToDocumentVerification() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            VendorDocumentChecklistScreen(draft: _currentDraft),
      ),
    );
  }

  void _showSaveDraftSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: VendorColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Icon(
                Icons.bookmark_added_rounded,
                color: VendorColors.primaryOrange,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                'Registration Draft Saved',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your business details are temporarily saved in local session memory. You can resume setup anytime.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: 'Close',
                variant: ButtonVariant.secondary,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _currentDraft;
    final categoryLabel = d.customBusinessCategory ?? d.businessCategory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Business Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress (Step 10 of 10)
              const VendorRegistrationProgress(currentStep: 10),

              const SizedBox(height: 20),

              // Review Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Review Your Business Details',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: VendorColors.primaryText,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Check your information carefully before continuing.',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: VendorColors.successLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 14,
                          color: VendorColors.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '100% Ready',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // SECTION 1: BUSINESS IDENTITY
              BusinessReviewSection(
                title: 'Business Identity',
                icon: Icons.storefront_rounded,
                onEdit: () => _navigateToScreen(
                  VendorBusinessInformationScreen(draft: d),
                ),
                children: [
                  BusinessReviewRow(
                    label: 'Business Name',
                    value: d.businessName,
                  ),
                  if (d.businessDisplayName != null)
                    BusinessReviewRow(
                      label: 'Display Name',
                      value: d.businessDisplayName!,
                    ),
                  BusinessReviewRow(
                    label: 'Vendor Type',
                    customValue: Row(
                      children: [
                        Text(
                          d.vendorType.name,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () =>
                              _navigateToScreen(VendorTypeScreen(draft: d)),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 13,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BusinessReviewRow(label: 'Category', value: categoryLabel),
                  BusinessReviewRow(
                    label: 'Description',
                    value: d.businessDescription,
                  ),
                  if (d.establishmentYear != null)
                    BusinessReviewRow(
                      label: 'Est. Year',
                      value: d.establishmentYear!,
                    ),
                  if (d.shopType != null)
                    BusinessReviewRow(
                      label: 'Shop Type',
                      value: d.shopType!.label,
                    ),
                  if (d.serviceBusinessType != null)
                    BusinessReviewRow(
                      label: 'Service Entity',
                      value: d.serviceBusinessType!.label,
                    ),
                  if (d.organizerType != null)
                    BusinessReviewRow(
                      label: 'Organizer Entity',
                      value: d.organizerType!.label,
                    ),
                ],
              ),

              // SECTION 2: OWNER DETAILS
              BusinessReviewSection(
                title: 'Owner Information',
                icon: Icons.person_outline_rounded,
                onEdit: () =>
                    _navigateToScreen(VendorOwnerDetailsScreen(draft: d)),
                children: [
                  BusinessReviewRow(
                    label: 'Legal Name',
                    value: d.ownerLegalName,
                  ),
                  if (d.ownerDisplayName != null)
                    BusinessReviewRow(
                      label: 'Display Name',
                      value: d.ownerDisplayName!,
                    ),
                  BusinessReviewRow(label: 'Role', value: d.ownerRole.label),
                  BusinessReviewRow(
                    label: 'Private Phone',
                    value: _maskPhone(d.ownerMobile),
                  ),
                  BusinessReviewRow(
                    label: 'Private Email',
                    value: _maskEmail(d.ownerEmail),
                  ),
                ],
              ),

              // SECTION 3: BUSINESS CONTACT
              BusinessReviewSection(
                title: 'Public Contact Channels',
                icon: Icons.phone_in_talk_outlined,
                onEdit: () =>
                    _navigateToScreen(VendorContactInformationScreen(draft: d)),
                children: [
                  BusinessReviewRow(
                    label: 'Helpline Mobile',
                    value: '+91 ${d.businessContactMobile}',
                  ),
                  BusinessReviewRow(
                    label: 'Support Email',
                    value: d.businessContactEmail,
                  ),
                  if (d.whatsappNumber != null)
                    BusinessReviewRow(
                      label: 'WhatsApp',
                      value: '+91 ${d.whatsappNumber}',
                    ),
                  if (d.website != null)
                    BusinessReviewRow(label: 'Website', value: d.website!),
                  if (d.instagram != null)
                    BusinessReviewRow(
                      label: 'Instagram',
                      value: '@${d.instagram!.replaceAll("@", "")}',
                    ),
                ],
              ),

              // SECTION 4: BUSINESS LOCATION
              BusinessReviewSection(
                title: 'Business Location',
                icon: Icons.location_on_outlined,
                onEdit: () =>
                    _navigateToScreen(VendorBusinessAddressScreen(draft: d)),
                children: [
                  BusinessReviewRow(
                    label: 'Premises Type',
                    value: d.addressType.label,
                  ),
                  BusinessReviewRow(
                    label: 'Full Address',
                    value: d.fullAddress,
                  ),
                  BusinessReviewRow(
                    label: 'City & State',
                    value: '${d.city}, ${d.state} - ${d.pinCode}',
                  ),
                  BusinessReviewRow(
                    label: 'Map Location',
                    customValue: Row(
                      children: [
                        Text(
                          d.mapLocationConfirmed
                              ? 'Confirmed Pin'
                              : 'Standard Address',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _navigateToScreen(
                            VendorMapLocationScreen(draft: d),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 13,
                            color: VendorColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // SECTION 5: WORKING HOURS
              BusinessReviewSection(
                title: 'Working Hours',
                icon: Icons.access_time_rounded,
                onEdit: () =>
                    _navigateToScreen(VendorWorkingHoursScreen(draft: d)),
                children: [
                  BusinessReviewRow(
                    label: 'Schedule Mode',
                    value: d.isOpen24Hours
                        ? '24/7 Hours'
                        : d.isSameHoursEveryDay
                        ? 'Same Hours Every Day'
                        : 'Standard Weekly Schedule',
                  ),
                  ...d.weeklySchedule.map((day) {
                    return BusinessReviewRow(
                      label: day.dayName,
                      value: day.isOpen
                          ? '${day.openingTime} - ${day.closingTime}'
                          : 'Closed',
                    );
                  }),
                ],
              ),

              // SECTION 6: SERVICE AREA
              BusinessReviewSection(
                title: 'Service & Operations Reach',
                icon: Icons.map_outlined,
                onEdit: () =>
                    _navigateToScreen(VendorServiceAreaScreen(draft: d)),
                children: [
                  if (d.vendorType == VendorCategoryType.retailShop) ...[
                    BusinessReviewRow(
                      label: 'Local Delivery',
                      value: d.localDeliveryAvailable ? 'Active' : 'Disabled',
                    ),
                    BusinessReviewRow(
                      label: 'Store Pickup',
                      value: d.storePickupAvailable ? 'Active' : 'Disabled',
                    ),
                    BusinessReviewRow(
                      label: 'Delivery Radius',
                      value: '${d.deliveryRadiusKm} km',
                    ),
                  ] else if (d.vendorType ==
                      VendorCategoryType.localServices) ...[
                    BusinessReviewRow(
                      label: 'Service Radius',
                      value: '${d.serviceRadiusKm} km',
                    ),
                    BusinessReviewRow(
                      label: 'Key Localities',
                      value: d.serviceLocalities.join(', '),
                    ),
                  ] else ...[
                    BusinessReviewRow(
                      label: 'Coverage Scope',
                      value: d.eventCoverageType.label,
                    ),
                    BusinessReviewRow(
                      label: 'Active Cities',
                      value: d.coveredCities.join(', '),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              // Disclaimer Notice
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: VendorColors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Check your details before you submit.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: VendorColors.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 24),

              // Primary CTA: Continue to Document Verification
              PrimaryButton(
                text: 'Continue to Document Verification',
                onPressed: _continueToDocumentVerification,
              ),

              const SizedBox(height: 10),

              // Secondary CTA: Save Draft
              PrimaryButton(
                text: 'Save Draft',
                variant: ButtonVariant.outline,
                onPressed: _showSaveDraftSheet,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
