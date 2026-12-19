import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../widgets/payout_method_card.dart';
import '../widgets/verification_progress_header.dart';
import 'vendor_verification_status_screen.dart';

/// SCREEN 24 – PAYOUT DETAILS SETUP SCREEN
/// Select future settlement channel with masked mock account demonstration.
class VendorPayoutDetailsScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorPayoutDetailsScreen({super.key, required this.draft});

  @override
  State<VendorPayoutDetailsScreen> createState() =>
      _VendorPayoutDetailsScreenState();
}

class _VendorPayoutDetailsScreenState extends State<VendorPayoutDetailsScreen> {
  late String _selectedPayoutMethod;
  late bool _isConfigured;

  @override
  void initState() {
    super.initState();
    _selectedPayoutMethod = widget.draft.payoutMethod;
    _isConfigured = widget.draft.isPayoutConfigured;
  }

  void _handleContinue() {
    final updatedDraft = widget.draft.copyWith(
      payoutMethod: _selectedPayoutMethod,
      isPayoutConfigured: true,
      verificationStatus: VendorVerificationStatus.submitted,
      submissionDate: '13 Nov 2026',
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            VendorVerificationStatusScreen(draft: updatedDraft),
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
        title: const Text('Payout Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () {
            final updatedDraft = widget.draft.copyWith(
              payoutMethod: _selectedPayoutMethod,
              isPayoutConfigured: _isConfigured,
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
              // Progress (Step 4 of 4)
              const VerificationProgressHeader(currentStep: 4),

              const SizedBox(height: 16),

              // Mandatory Backend Integration Notice
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD8BF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Color(0xFFFF6B00),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Secure payout configuration will be available after backend integration and the required verification process.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFC2410C),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Settlement Payout Configuration',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Configure how Passwala will credit your daily order settlements, service fees, and event ticket revenues.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // Payout Methods Selection
              Text(
                'Select Settlement Method *',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),

              PayoutMethodCard(
                title: 'Bank Account Transfer',
                subtitle:
                    'Direct NEFT / RTGS credit to commercial bank account',
                icon: Icons.account_balance_rounded,
                isSelected: _selectedPayoutMethod == 'Bank Transfer',
                onTap: () {
                  setState(() {
                    _selectedPayoutMethod = 'Bank Transfer';
                    _isConfigured = true;
                  });
                },
              ),

              const SizedBox(height: 10),

              PayoutMethodCard(
                title: 'Business UPI VPA',
                subtitle: 'Instant daily settlement via registered UPI handle',
                icon: Icons.qr_code_2_rounded,
                isSelected: _selectedPayoutMethod == 'UPI',
                onTap: () {
                  setState(() {
                    _selectedPayoutMethod = 'UPI';
                    _isConfigured = true;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Masked Preview Container
              Text(
                'Settlement Account',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),

              if (_selectedPayoutMethod == 'Bank Transfer')
                _buildBankTransferPreview(ownerName)
              else
                _buildUpiPreview(ownerName),

              const SizedBox(height: 16),

              // Financial Security Notice
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VendorColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: VendorColors.borderSubtle),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Financial Privacy: Payout settings are used strictly for receiving credits from Passwala orders. Passwala will never ask for PINs, banking passwords, or initiate debit charges.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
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
              const SizedBox(height: 20),

              // Proceed CTA
              PrimaryButton(
                text: 'Proceed to Verification Status',
                onPressed: _handleContinue,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBankTransferPreview(String ownerName) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        children: [
          _buildDetailRow('Account Beneficiary', ownerName),
          const Divider(height: 14, color: VendorColors.borderSubtle),
          _buildDetailRow('Bank', 'Not added yet'),
          const Divider(height: 14, color: VendorColors.borderSubtle),
          _buildDetailRow('Account number', 'Not added yet'),
          const Divider(height: 14, color: VendorColors.borderSubtle),
          _buildDetailRow('IFSC', 'Not added yet'),
          const Divider(height: 14, color: VendorColors.borderSubtle),
          _buildDetailRow('Payouts', 'Start once your shop is live'),
        ],
      ),
    );
  }

  Widget _buildUpiPreview(String ownerName) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VendorColors.border),
      ),
      child: Column(
        children: [
          _buildDetailRow('Registered Name', ownerName),
          const Divider(height: 14, color: VendorColors.borderSubtle),
          _buildDetailRow('UPI ID', 'Not added yet'),
          const Divider(height: 14, color: VendorColors.borderSubtle),
          _buildDetailRow('Payouts', 'Start once your shop is live'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: VendorColors.secondaryText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: VendorColors.primaryText,
          ),
        ),
      ],
    );
  }
}
