import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/form_section.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../authentication/presentation/widgets/vendor_phone_field.dart';
import '../../../authentication/presentation/widgets/vendor_text_field.dart';
import '../../data/models/vendor_registration_draft.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_business_information_screen.dart';

/// SCREEN 13 – OWNER DETAILS SCREEN
/// Review and refine legal ownership information, prefilled from onboarding registration.
class VendorOwnerDetailsScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorOwnerDetailsScreen({super.key, required this.draft});

  @override
  State<VendorOwnerDetailsScreen> createState() =>
      _VendorOwnerDetailsScreenState();
}

class _VendorOwnerDetailsScreenState extends State<VendorOwnerDetailsScreen> {
  late final TextEditingController _legalNameController;
  late final TextEditingController _displayNameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _altMobileController;

  late OwnerRole _selectedRole;

  String? _legalNameError;
  String? _mobileError;
  String? _emailError;
  String? _altMobileError;

  @override
  void initState() {
    super.initState();
    // Prefill values from Screen 08 Registration
    _legalNameController = TextEditingController(
      text: widget.draft.ownerLegalName,
    );
    _displayNameController = TextEditingController(
      text: widget.draft.ownerDisplayName ?? '',
    );
    _mobileController = TextEditingController(text: widget.draft.ownerMobile);
    _emailController = TextEditingController(text: widget.draft.ownerEmail);
    _altMobileController = TextEditingController(
      text: widget.draft.alternateMobile ?? '',
    );
    _selectedRole = widget.draft.ownerRole;
  }

  @override
  void dispose() {
    _legalNameController.dispose();
    _displayNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _altMobileController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    bool isValid = true;
    final legalName = _legalNameController.text.trim();
    final mobile = _mobileController.text.trim();
    final email = _emailController.text.trim();
    final altMobile = _altMobileController.text.trim();

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    setState(() {
      if (legalName.isEmpty) {
        _legalNameError = 'Full legal name is required';
        isValid = false;
      } else {
        _legalNameError = null;
      }

      if (mobile.isEmpty) {
        _mobileError = 'Primary mobile number is required';
        isValid = false;
      } else if (mobile.length != 10) {
        _mobileError = 'Enter a valid 10-digit mobile number';
        isValid = false;
      } else {
        _mobileError = null;
      }

      if (email.isEmpty) {
        _emailError = 'Email address is required';
        isValid = false;
      } else if (!emailRegex.hasMatch(email)) {
        _emailError = 'Enter a valid email address';
        isValid = false;
      } else {
        _emailError = null;
      }

      if (altMobile.isNotEmpty && altMobile.length != 10) {
        _altMobileError = 'Alternate mobile number must be 10 digits';
        isValid = false;
      } else {
        _altMobileError = null;
      }
    });

    return isValid;
  }

  void _handleContinue() {
    if (!_validateForm()) return;

    final updatedDraft = widget.draft.copyWith(
      ownerLegalName: _legalNameController.text.trim(),
      ownerDisplayName: _displayNameController.text.trim().isNotEmpty
          ? _displayNameController.text.trim()
          : null,
      ownerMobile: _mobileController.text.trim(),
      ownerEmail: _emailController.text.trim(),
      alternateMobile: _altMobileController.text.trim().isNotEmpty
          ? _altMobileController.text.trim()
          : null,
      ownerRole: _selectedRole,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            VendorBusinessInformationScreen(draft: updatedDraft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Owner Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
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
              // Progress (Step 3 of 5)
              const VendorRegistrationProgress(currentStep: 3),

              const SizedBox(height: 20),

              // Owner Avatar Header
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: const BoxDecoration(
                      color: VendorColors.lightOrange,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.person_rounded,
                        size: 32,
                        color: VendorColors.primaryOrange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Business Owner Profile',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: VendorColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Prefilled from your partner registration.',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Full Legal Name
              VendorTextField(
                label: 'Full Legal Name (as per Govt ID)',
                hintText: 'Full name as on your ID',
                controller: _legalNameController,
                textCapitalization: TextCapitalization.words,
                isRequired: true,
                errorText: _legalNameError,
                onChanged: (_) {
                  if (_legalNameError != null) {
                    setState(() => _legalNameError = null);
                  }
                },
              ),

              const SizedBox(height: 16),

              // Display Name (Optional)
              VendorTextField(
                label: 'Public Display Name (Optional)',
                hintText: 'Short name (optional)',
                controller: _displayNameController,
                textCapitalization: TextCapitalization.words,
                isRequired: false,
              ),

              const SizedBox(height: 16),

              // Primary Mobile Number
              VendorPhoneField(
                label: 'Primary Owner Mobile Number',
                controller: _mobileController,
                isRequired: true,
                errorText: _mobileError,
                onChanged: (_) {
                  if (_mobileError != null) setState(() => _mobileError = null);
                },
              ),

              const SizedBox(height: 16),

              // Email Address
              VendorTextField(
                label: 'Owner Email Address',
                hintText: 'e.g. owner@business.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                isRequired: true,
                errorText: _emailError,
                onChanged: (_) {
                  if (_emailError != null) setState(() => _emailError = null);
                },
              ),

              const SizedBox(height: 16),

              // Alternate Mobile (Optional)
              VendorPhoneField(
                label: 'Alternate Mobile Number (Optional)',
                controller: _altMobileController,
                isRequired: false,
                errorText: _altMobileError,
                onChanged: (_) {
                  if (_altMobileError != null) {
                    setState(() => _altMobileError = null);
                  }
                },
              ),

              const SizedBox(height: 18),

              // Owner Role Selector
              Text(
                'Your Role in the Business *',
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
                children: OwnerRole.values.map((role) {
                  final isSelected = _selectedRole == role;
                  return ChoiceChip(
                    label: Text(role.label),
                    selected: isSelected,
                    selectedColor: VendorColors.lightOrange,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : VendorColors.border,
                      width: isSelected ? 1.6 : 1.0,
                    ),
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? VendorColors.primaryOrange
                          : VendorColors.primaryText,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedRole = role);
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Privacy Notice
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
                      Icons.lock_person_outlined,
                      size: 16,
                      color: VendorColors.secondaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Privacy Guard: Owner personal contact information is kept strictly confidential and used only for statutory compliance, settlements, and security alerts. You will set separate public customer contact details in Step 5.',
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
              const SizedBox(height: 20),

              // Continue CTA
              PrimaryButton(text: 'Continue', onPressed: _handleContinue),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
