import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../document_verification/presentation/screens/vendor_document_checklist_screen.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../../vendor_registration/presentation/screens/vendor_business_address_screen.dart';
import '../../../vendor_registration/presentation/screens/vendor_business_information_screen.dart';
import '../../../vendor_registration/presentation/screens/vendor_contact_information_screen.dart';
import '../../../vendor_registration/presentation/screens/vendor_map_location_screen.dart';
import '../../../vendor_registration/presentation/screens/vendor_owner_details_screen.dart';
import '../../../vendor_registration/presentation/screens/vendor_service_area_screen.dart';
import '../../../vendor_registration/presentation/screens/vendor_working_hours_screen.dart';
import '../../../account/presentation/screens/vendor_business_profile_preview_screen.dart';
import '../widgets/dashboard_preview_banner.dart';

/// SCREEN 30 – BUSINESS OVERVIEW
/// Comprehensive profile hub uniting business identity, owner data, contacts, operations, and verification status with Edit access.
class VendorBusinessOverviewScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorBusinessOverviewScreen({super.key, required this.draft});

  @override
  State<VendorBusinessOverviewScreen> createState() =>
      _VendorBusinessOverviewScreenState();
}

class _VendorBusinessOverviewScreenState
    extends State<VendorBusinessOverviewScreen> {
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
    return phone.isNotEmpty ? '+91 $phone' : 'Not Provided';
  }

  String _maskEmail(String email) {
    if (!email.contains('@')) return email.isNotEmpty ? email : 'Not Provided';
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];
    final maskedName = name.length > 2
        ? '${name[0]}***${name[name.length - 1]}'
        : '$name*';
    return '$maskedName@$domain';
  }

  double _calculateCompletion() {
    int total = 10;
    int count = 0;
    if (_currentDraft.businessName.isNotEmpty) count++;
    if (_currentDraft.ownerLegalName.isNotEmpty) count++;
    if (_currentDraft.businessContactMobile.isNotEmpty) count++;
    if (_currentDraft.streetRoad.isNotEmpty) count++;
    if (_currentDraft.mapLocationConfirmed) count++;
    if (_currentDraft.weeklySchedule.isNotEmpty) count++;
    if (_currentDraft.serviceRadiusKm > 0 ||
        _currentDraft.coveredCities.isNotEmpty) {
      count++;
    }
    if (_currentDraft.isBusinessProofUploaded) count++;
    if (_currentDraft.isIdentityProofUploaded) count++;
    if (_currentDraft.isPayoutConfigured) count++;
    return (count / total).clamp(0.0, 1.0);
  }

  Future<void> _navigateToEdit(Widget screen) async {
    final result = await Navigator.of(context).push<VendorRegistrationDraft>(
      MaterialPageRoute(builder: (context) => screen),
    );
    if (result != null && mounted) {
      setState(() => _currentDraft = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _currentDraft;
    final completion = _calculateCompletion();
    final businessTitle = d.businessName.isNotEmpty
        ? d.businessName
        : 'Your Business';
    final categoryLabel = d.customBusinessCategory ?? d.businessCategory;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Business Profile Overview',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(_currentDraft),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.visibility_outlined, size: 22),
            tooltip: 'Storefront',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      VendorBusinessProfilePreviewScreen(draft: _currentDraft),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Read-Only Preview Banner
                DashboardPreviewBanner(status: d.verificationStatus),

                // Profile Completion Progress Indicator
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: VendorColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Profile Setup Progress',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: VendorColors.lightOrange,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${(completion * 100).toInt()}% Ready',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: VendorColors.primaryOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: completion,
                          minHeight: 6,
                          backgroundColor: VendorColors.borderSubtle,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            VendorColors.primaryOrange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Note: High profile completion indicates all registration details are entered. Verification approval is separate and processed by the Passwala Admin.',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: VendorColors.secondaryText,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 1. Business Identity Card
                _buildSectionCard(
                  title: '1. Business Identity',
                  icon: Icons.store_rounded,
                  onEdit: () => _navigateToEdit(
                    VendorBusinessInformationScreen(draft: d),
                  ),
                  children: [
                    _buildRow('Business Legal Name', businessTitle),
                    _buildRow(
                      'Display Name',
                      d.businessDisplayName ?? businessTitle,
                    ),
                    _buildRow('Vendor Type', d.vendorType.title),
                    _buildRow(
                      'Primary Category',
                      categoryLabel.isNotEmpty ? categoryLabel : 'Unspecified',
                    ),
                    _buildRow(
                      'Establishment Year',
                      d.establishmentYear ?? 'Not Provided',
                    ),
                    if (d.businessDescription.isNotEmpty)
                      _buildRow('About Store', d.businessDescription),
                  ],
                ),

                const SizedBox(height: 14),

                // 2. Owner Information (Masked)
                _buildSectionCard(
                  title: '2. Owner Credentials (Masked)',
                  icon: Icons.person_rounded,
                  onEdit: () =>
                      _navigateToEdit(VendorOwnerDetailsScreen(draft: d)),
                  children: [
                    _buildRow(
                      'Owner Legal Name',
                      d.ownerLegalName.isNotEmpty
                          ? d.ownerLegalName
                          : 'Not Set',
                    ),
                    _buildRow('Role in Business', d.ownerRole.label),
                    _buildRow('Personal Mobile', _maskPhone(d.ownerMobile)),
                    _buildRow('Personal Email', _maskEmail(d.ownerEmail)),
                  ],
                ),

                const SizedBox(height: 14),

                // 3. Business Contact
                _buildSectionCard(
                  title: '3. Public Business Contact',
                  icon: Icons.contact_phone_rounded,
                  onEdit: () =>
                      _navigateToEdit(VendorContactInformationScreen(draft: d)),
                  children: [
                    _buildRow(
                      'Support Mobile',
                      d.businessContactMobile.isNotEmpty
                          ? d.businessContactMobile
                          : 'Not Set',
                    ),
                    _buildRow(
                      'Support Email',
                      d.businessContactEmail.isNotEmpty
                          ? d.businessContactEmail
                          : 'Not Set',
                    ),
                    _buildRow(
                      'WhatsApp Number',
                      d.whatsappNumber != null && d.whatsappNumber!.isNotEmpty
                          ? d.whatsappNumber!
                          : 'Not Set',
                    ),
                    _buildRow(
                      'Website Link',
                      d.website != null && d.website!.isNotEmpty
                          ? d.website!
                          : 'Not Added',
                    ),
                    _buildRow(
                      'Instagram Handle',
                      d.instagram != null && d.instagram!.isNotEmpty
                          ? '@${d.instagram}'
                          : 'Not Added',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 4. Business Location
                _buildSectionCard(
                  title: '4. Physical Address & Location',
                  icon: Icons.place_rounded,
                  onEdit: () =>
                      _navigateToEdit(VendorBusinessAddressScreen(draft: d)),
                  secondaryEditLabel: 'Edit Pin',
                  onSecondaryEdit: () =>
                      _navigateToEdit(VendorMapLocationScreen(draft: d)),
                  children: [
                    _buildRow('Address Type', d.addressType.label),
                    _buildRow(
                      'Street Address',
                      '${d.buildingName} ${d.streetRoad}'.trim(),
                    ),
                    _buildRow(
                      'Area / Locality',
                      d.areaLocality.isNotEmpty ? d.areaLocality : 'Not Set',
                    ),
                    _buildRow('City & State', '${d.city}, ${d.state}'),
                    _buildRow(
                      'PIN Code',
                      d.pinCode.isNotEmpty ? d.pinCode : 'Not Set',
                    ),
                    _buildRow(
                      'GPS Pin Location',
                      d.mapLocationConfirmed
                          ? 'Confirmed Pin on Map'
                          : 'Estimated Base Point',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 5. Business Operations
                _buildSectionCard(
                  title: '5. Working Hours & Operations',
                  icon: Icons.schedule_rounded,
                  onEdit: () =>
                      _navigateToEdit(VendorWorkingHoursScreen(draft: d)),
                  secondaryEditLabel: 'Edit Area',
                  onSecondaryEdit: () =>
                      _navigateToEdit(VendorServiceAreaScreen(draft: d)),
                  children: [
                    _buildRow(
                      'Operating Schedule',
                      d.isOpen24Hours
                          ? 'Open 24/7'
                          : '${d.weeklySchedule.where((day) => day.isOpen).length} Working Days Configured',
                    ),
                    if (d.vendorType == VendorCategoryType.retailShop) ...[
                      _buildRow(
                        'Local Delivery',
                        d.localDeliveryAvailable
                            ? 'Active (${d.deliveryRadiusKm} km)'
                            : 'Disabled',
                      ),
                      _buildRow(
                        'Store Pickup',
                        d.storePickupAvailable ? 'Enabled' : 'Disabled',
                      ),
                    ] else if (d.vendorType ==
                        VendorCategoryType.localServices) ...[
                      _buildRow(
                        'Service Radius',
                        '${d.serviceRadiusKm} km coverage',
                      ),
                      _buildRow(
                        'Coverage Localities',
                        d.serviceLocalities.join(', '),
                      ),
                    ] else if (d.vendorType ==
                        VendorCategoryType.eventOrganizer) ...[
                      _buildRow('Scope Scope', d.eventCoverageType.label),
                      _buildRow('Primary City', d.primaryCity),
                      if (d.coveredCities.isNotEmpty)
                        _buildRow('Covered Cities', d.coveredCities.join(', ')),
                    ],
                  ],
                ),

                const SizedBox(height: 14),

                // 6. Verification Overview
                _buildSectionCard(
                  title: '6. Compliance & Documents',
                  icon: Icons.verified_user_rounded,
                  onEdit: () =>
                      _navigateToEdit(VendorDocumentChecklistScreen(draft: d)),
                  children: [
                    _buildRow(
                      'Business Proof',
                      d.isBusinessProofUploaded
                          ? d.businessProofType
                          : 'Pending Attachment',
                    ),
                    _buildRow(
                      'Owner Identity Proof',
                      d.isIdentityProofUploaded
                          ? d.identityProofType
                          : 'Pending Attachment',
                    ),
                    _buildRow(
                      'Payout Setup',
                      d.isPayoutConfigured
                          ? '${d.payoutMethod} (Preference Noted)'
                          : 'Later Setup / Pending Integration',
                    ),
                    _buildRow(
                      'Audit Lifecycle Status',
                      d.verificationStatus.label,
                    ),
                  ],
                ),

                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required VoidCallback onEdit,
    String editLabel = 'Edit',
    String? secondaryEditLabel,
    VoidCallback? onSecondaryEdit,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: VendorColors.primaryOrange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: VendorColors.primaryText,
                  ),
                ),
              ),
              if (secondaryEditLabel != null && onSecondaryEdit != null) ...[
                InkWell(
                  onTap: onSecondaryEdit,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_location_alt_outlined,
                          size: 13,
                          color: VendorColors.secondaryText,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          secondaryEditLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.edit_outlined,
                        size: 13,
                        color: VendorColors.primaryOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        editLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: VendorColors.primaryOrange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: VendorColors.borderSubtle),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: VendorColors.secondaryText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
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
