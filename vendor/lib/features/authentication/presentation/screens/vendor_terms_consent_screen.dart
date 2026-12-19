import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/auth_badge_icons.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../onboarding/presentation/screens/vendor_onboarding_wizard_screen.dart';

/// SCREEN 10 – VENDOR TERMS & CONSENT SCREEN
/// Clean consent screen with document security badge, two clear compliance checkboxes,
/// and continue navigation to registration onboarding.
class VendorTermsConsentScreen extends StatefulWidget {
  final String? initialName;
  final String? initialPhone;
  final String? initialEmail;

  const VendorTermsConsentScreen({
    super.key,
    this.initialName,
    this.initialPhone,
    this.initialEmail,
  });

  @override
  State<VendorTermsConsentScreen> createState() =>
      _VendorTermsConsentScreenState();
}

class _VendorTermsConsentScreenState extends State<VendorTermsConsentScreen> {
  bool _agreeTerms = true;
  bool _agreePrivacy = true;

  void _handleContinue() {
    if (!_agreeTerms || !_agreePrivacy) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please accept both Terms & Conditions and Privacy Policy to proceed.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => VendorOnboardingWizardScreen(
          initialName: widget.initialName,
          initialPhone: widget.initialPhone,
          initialEmail: widget.initialEmail,
        ),
      ),
    );
  }

  void _showPolicyModal({required String title, required String body}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: VendorColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VendorColors.secondaryText,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Got It',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: VendorColors.primaryText,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              // Document Emblem with Green Verified Badge
              const Center(child: AuthDocumentBadge(size: 88)),

              const SizedBox(height: 24),

              // Heading
              Text(
                'Terms & Conditions',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 10),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Please read and accept our Terms & Conditions and Privacy Policy to continue.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: VendorColors.secondaryText,
                    height: 1.45,
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // Checkbox 1: Terms & Conditions
              _buildCheckboxRow(
                value: _agreeTerms,
                label: 'I agree to Terms & Conditions',
                onChanged: (val) => setState(() => _agreeTerms = val ?? false),
                onInfoTap: () => _showPolicyModal(
                  title: 'Terms & Conditions',
                  body:
                      '1. Merchant Obligations: Maintain high quality standards for listed products, services, and events.\n2. Payout Settlements: Disbursements occur to verified bank accounts following order completion.\n3. Compliance: Abide by applicable local Indian commercial laws.',
                ),
              ),

              const SizedBox(height: 16),

              // Checkbox 2: Privacy Policy
              _buildCheckboxRow(
                value: _agreePrivacy,
                label: 'I agree to Privacy Policy',
                onChanged: (val) =>
                    setState(() => _agreePrivacy = val ?? false),
                onInfoTap: () => _showPolicyModal(
                  title: 'Privacy Policy',
                  body:
                      'We collect and store your business name, operating hours, and location to display your storefront to Passwala customers. Banking and legal credentials remain securely encrypted.',
                ),
              ),

              const Spacer(),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxRow({
    required bool value,
    required String label,
    required ValueChanged<bool?> onChanged,
    required VoidCallback onInfoTap,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value ? VendorColors.primaryOrange : VendorColors.border,
          width: value ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => onChanged(!value),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? VendorColors.primaryOrange : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value
                      ? VendorColors.primaryOrange
                      : VendorColors.border,
                  width: 1.5,
                ),
              ),
              child: value
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: InkWell(
              onTap: () => onChanged(!value),
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: VendorColors.primaryText,
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: VendorColors.secondaryText,
            ),
            onPressed: onInfoTap,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
