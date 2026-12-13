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
import 'vendor_identity_proof_screen.dart';

/// SCREEN 22 – BUSINESS PROOF VERIFICATION SCREEN
/// Select and simulate attachment of commercial trade licenses or registration certificates.
class VendorBusinessProofScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorBusinessProofScreen({
    super.key,
    required this.draft,
  });

  @override
  State<VendorBusinessProofScreen> createState() =>
      _VendorBusinessProofScreenState();
}

class _VendorBusinessProofScreenState extends State<VendorBusinessProofScreen> {
  late String _selectedDocType;
  late String? _uploadedFileName;

  static const List<String> _businessDocTypes = [
    'Shop & Establishment Certificate',
    'GST Registration Certificate',
    'Municipal Trade License',
    'Business Registration (MSME/Udyam)',
    'Other Business Proof',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDocType = widget.draft.businessProofType;
    _uploadedFileName = widget.draft.businessProofFileName;
  }

  void _handleContinue() {
    if (_uploadedFileName == null || _uploadedFileName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: VendorColors.primaryText,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: Text(
            'Please attach your business proof document to proceed',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
        ),
      );
      return;
    }

    final updatedDraft = widget.draft.copyWith(
      businessProofType: _selectedDocType,
      businessProofFileName: _uploadedFileName,
      isBusinessProofUploaded: true,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorIdentityProofScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Business Proof'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () {
            final updatedDraft = widget.draft.copyWith(
              businessProofType: _selectedDocType,
              businessProofFileName: _uploadedFileName,
              isBusinessProofUploaded: _uploadedFileName != null && _uploadedFileName!.isNotEmpty,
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
              // Progress (Step 2 of 4)
              const VerificationProgressHeader(currentStep: 2),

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
                        'DEMO ONLY: Simulated document workflow. No actual documents, camera, or local storage are accessed. Document numbers are not collected.',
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
                'Upload Business Registration Proof',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Provide documentation verifying that your business is legally registered to operate.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 20),

              // Document Type Selector
              Text(
                'Select Document Type *',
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
                children: _businessDocTypes.map((type) {
                  final isSelected = _selectedDocType == type;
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
                      if (val) setState(() => _selectedDocType = type);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Mock Upload Card
              MockUploadCard(
                title: _selectedDocType,
                subtitle: 'Attach official document in PDF, JPG, or PNG format',
                uploadedFileName: _uploadedFileName,
                onFileUploaded: (file) {
                  setState(() => _uploadedFileName = file);
                },
              ),

              const SizedBox(height: 18),

              // Acceptable Documents Help Information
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
                          Icons.help_outline_rounded,
                          size: 16,
                          color: VendorColors.primaryOrange,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Acceptable Document Guidelines',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: VendorColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildGuidelineItem('Trade name on certificate must match "${widget.draft.businessName}".'),
                    _buildGuidelineItem('Document should be clearly legible with official municipal or government seals.'),
                    _buildGuidelineItem('DEMO ONLY: No genuine document numbers (GSTIN/Trade License) or files are collected.'),
                  ],
                ),
              ),

              const Spacer(),
              const SizedBox(height: 20),

              // Continue CTA
              PrimaryButton(
                text: 'Continue to Identity Proof',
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
