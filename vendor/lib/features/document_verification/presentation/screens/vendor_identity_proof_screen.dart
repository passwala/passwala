import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/mock_upload_card.dart';
import '../widgets/verification_progress_header.dart';
import 'vendor_payout_details_screen.dart';

/// SCREEN 23 – OWNER IDENTITY PROOF SCREEN
/// Select and simulate attachment of authorized business owner identification.
class VendorIdentityProofScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorIdentityProofScreen({
    super.key,
    required this.draft,
  });

  @override
  State<VendorIdentityProofScreen> createState() =>
      _VendorIdentityProofScreenState();
}

class _VendorIdentityProofScreenState extends State<VendorIdentityProofScreen> {
  late String _selectedIdType;
  late String? _uploadedFileName;

  static const List<String> _identityDocTypes = [
    'PAN Card',
    'Aadhaar Card',
    'Passport',
    'Driving Licence',
    'Other Photo ID',
  ];

  @override
  void initState() {
    super.initState();
    _selectedIdType = widget.draft.identityProofType;
    _uploadedFileName = widget.draft.identityProofFileName;
  }

  void _handleContinue() {
    if (_uploadedFileName == null || _uploadedFileName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: VendorColors.primaryText,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: Text(
            'Please attach your identity proof document to proceed',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
        ),
      );
      return;
    }

    final updatedDraft = widget.draft.copyWith(
      identityProofType: _selectedIdType,
      identityProofFileName: _uploadedFileName,
      isIdentityProofUploaded: true,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorPayoutDetailsScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ownerName = widget.draft.ownerLegalName.isNotEmpty
        ? widget.draft.ownerLegalName
        : 'Registered Owner';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Identity Proof'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () {
            final updatedDraft = widget.draft.copyWith(
              identityProofType: _selectedIdType,
              identityProofFileName: _uploadedFileName,
              isIdentityProofUploaded: _uploadedFileName != null && _uploadedFileName!.isNotEmpty,
            );
            Navigator.of(context).pop(updatedDraft);
          },
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        color: formPageColor,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress (Step 3 of 4)
              const VerificationProgressHeader(currentStep: 3),

              const SizedBox(height: 16),

              // Demo Only Notice Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: VendorColors.primaryOrange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: VendorColors.primaryOrange),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'DEMO ONLY: Real identity numbers (Aadhaar/PAN/Passport) are never requested. Secure identity verification will be implemented later via official verification services.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.primaryOrange,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Upload Owner Identity Proof',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Verify legal ownership credentials for $ownerName. This ensures only authorized representatives manage store payouts.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // ID Type Selector
              Text(
                'Select Identity Document *',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _identityDocTypes.map((type) {
                  final isSelected = _selectedIdType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    selectedColor: VendorColors.lightOrange,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected ? VendorColors.primaryOrange : VendorColors.border,
                      width: isSelected ? 1.6 : 1.0,
                    ),
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? VendorColors.primaryOrange : VendorColors.primaryText,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedIdType = type);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Mock Upload Card
              MockUploadCard(
                title: _selectedIdType,
                subtitle: 'Front and back side of $ownerName\'s photo ID',
                uploadedFileName: _uploadedFileName,
                onFileUploaded: (file) {
                  setState(() => _uploadedFileName = file);
                },
              ),

              const SizedBox(height: 18),

              // Privacy & Security Safeguard Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.security_rounded,
                          size: 16,
                          color: VendorColors.success,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Identity Protection Standards',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildGuidelineItem('Name on identity card should match owner legal name "$ownerName".'),
                    _buildGuidelineItem('DEMO ONLY: No real document numbers (Aadhaar/PAN/Passport) are queried, required, or stored.'),
                    _buildGuidelineItem('Secure identity verification will be implemented later through certified backend compliance services.'),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 20),

              // Continue CTA
              PrimaryButton(
                text: 'Continue to Payout Setup',
                onPressed: _handleContinue,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuidelineItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: VendorColors.secondaryText)),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: VendorColors.secondaryText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
