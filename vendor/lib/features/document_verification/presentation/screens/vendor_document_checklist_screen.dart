import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/verification_document_card.dart';
import '../widgets/verification_progress_header.dart';
import 'vendor_business_proof_screen.dart';
import 'vendor_identity_proof_screen.dart';
import 'vendor_payout_details_screen.dart';

/// SCREEN 21 – VENDOR DOCUMENT CHECKLIST SCREEN
/// Gateway to partner KYC and statutory trade verification with status tracking.
class VendorDocumentChecklistScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorDocumentChecklistScreen({super.key, required this.draft});

  @override
  State<VendorDocumentChecklistScreen> createState() =>
      _VendorDocumentChecklistScreenState();
}

class _VendorDocumentChecklistScreenState
    extends State<VendorDocumentChecklistScreen> {
  late VendorRegistrationDraft _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
  }

  String _getBusinessProofDescription() {
    switch (_draft.vendorType) {
      case VendorCategoryType.retailShop:
        return 'Shop & Establishment, GST Certificate, or Municipal Trade License.';
      case VendorCategoryType.localServices:
        return 'Trade certificate, MSME/Udyam, or service practitioner registration.';
      case VendorCategoryType.eventOrganizer:
        return 'Company incorporation, GST certificate, or statutory event permissions.';
    }
  }

  Future<void> _openScreen(Widget screen) async {
    final result = await Navigator.of(context).push<VendorRegistrationDraft>(
      MaterialPageRoute(builder: (context) => screen),
    );
    if (result != null && mounted) {
      setState(() => _draft = result);
    }
  }

  void _handleContinue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorBusinessProofScreen(draft: _draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Verification'),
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
              // Verification Step 1 of 4
              const VerificationProgressHeader(currentStep: 1),

              const SizedBox(height: 20),

              // Title and explanation
              Text(
                'Partner Verification Checklist',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Passwala verifies business credentials to protect customers, ensure regulatory trade compliance, and activate verified payouts.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 20),

              // Checklist Item 1: Business Proof
              VerificationDocumentCard(
                title: 'Business Registration Proof',
                description: _getBusinessProofDescription(),
                icon: Icons.verified_user_outlined,
                isRequired:
                    _draft.vendorType != VendorCategoryType.localServices,
                badgeLabel:
                    _draft.vendorType == VendorCategoryType.localServices
                    ? 'Optional'
                    : 'Required',
                isCompleted: _draft.isBusinessProofUploaded,
                statusLabel: _draft.isBusinessProofUploaded
                    ? _draft.businessProofType
                    : 'Pending Attachment',
                onTap: () =>
                    _openScreen(VendorBusinessProofScreen(draft: _draft)),
              ),

              // Checklist Item 2: Owner Identity Proof
              VerificationDocumentCard(
                title: 'Business Owner Identity Proof',
                description:
                    'Government photo identification (PAN, Aadhaar, Passport, DL).',
                icon: Icons.badge_outlined,
                isRequired: true,
                badgeLabel: 'Required',
                isCompleted: _draft.isIdentityProofUploaded,
                statusLabel: _draft.isIdentityProofUploaded
                    ? _draft.identityProofType
                    : 'Pending Attachment',
                onTap: () =>
                    _openScreen(VendorIdentityProofScreen(draft: _draft)),
              ),

              // Checklist Item 3: Payout Setup (Later Setup Step)
              VerificationDocumentCard(
                title: 'Settlement Payout Configuration',
                description:
                    'Secure payout configuration will be set up after backend integration and verification.',
                icon: Icons.account_balance_outlined,
                isRequired: false,
                badgeLabel: 'Later Setup',
                isCompleted: false,
                statusLabel: _draft.isPayoutConfigured
                    ? '${_draft.payoutMethod} (Preference Noted)'
                    : 'Later Setup (Pending Integration)',
                onTap: () =>
                    _openScreen(VendorPayoutDetailsScreen(draft: _draft)),
              ),

              const SizedBox(height: 14),

              // Disclaimer: Submission != Automatic Approval
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Important Notice: Submitting verification documents initiates a manual compliance audit by the Passwala verification desk. Submission does not constitute automatic account approval or activation.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: VendorColors.primaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 24),

              // Continue CTA
              PrimaryButton(
                text: 'Start Verification',
                onPressed: _handleContinue,
              ),

              const SizedBox(height: 10),

              // Save Progress / Exit
              PrimaryButton(
                text: 'Save Progress for Later',
                variant: ButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
