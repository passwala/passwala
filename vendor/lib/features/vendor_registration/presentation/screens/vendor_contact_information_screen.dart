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
import '../widgets/business_contact_preview.dart';
import '../widgets/vendor_registration_progress.dart';
import 'vendor_business_address_screen.dart';

/// SCREEN 15 – BUSINESS CONTACT INFORMATION SCREEN
/// Public-facing customer contact channels and live storefront contact preview.
class VendorContactInformationScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorContactInformationScreen({super.key, required this.draft});

  @override
  State<VendorContactInformationScreen> createState() =>
      _VendorContactInformationScreenState();
}

class _VendorContactInformationScreenState
    extends State<VendorContactInformationScreen> {
  late final TextEditingController _businessMobileController;
  late final TextEditingController _businessEmailController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _websiteController;
  late final TextEditingController _instagramController;
  late final TextEditingController _facebookController;

  bool _sameAsMobileForWhatsapp = false;
  String? _mobileError;
  String? _emailError;
  String? _whatsappError;
  String? _websiteError;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Default to owner mobile / email if business contact wasn't provided yet
    final initialMobile = widget.draft.businessContactMobile.isNotEmpty
        ? widget.draft.businessContactMobile
        : widget.draft.ownerMobile;
    final initialEmail = widget.draft.businessContactEmail.isNotEmpty
        ? widget.draft.businessContactEmail
        : widget.draft.ownerEmail;

    _businessMobileController = TextEditingController(text: initialMobile);
    _businessEmailController = TextEditingController(text: initialEmail);
    _whatsappController = TextEditingController(
      text: widget.draft.whatsappNumber ?? '',
    );
    _websiteController = TextEditingController(
      text: widget.draft.website ?? '',
    );
    _instagramController = TextEditingController(
      text: widget.draft.instagram ?? '',
    );
    _facebookController = TextEditingController(
      text: widget.draft.facebook ?? '',
    );
  }

  @override
  void dispose() {
    _businessMobileController.dispose();
    _businessEmailController.dispose();
    _whatsappController.dispose();
    _websiteController.dispose();
    _instagramController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    bool isValid = true;
    final mobile = _businessMobileController.text.trim();
    final email = _businessEmailController.text.trim();
    final whatsapp = _whatsappController.text.trim();
    final website = _websiteController.text.trim();

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    setState(() {
      if (mobile.isEmpty) {
        _mobileError = 'Customer contact mobile is required';
        isValid = false;
      } else if (mobile.length != 10) {
        _mobileError = 'Enter a valid 10-digit mobile number';
        isValid = false;
      } else {
        _mobileError = null;
      }

      if (email.isEmpty) {
        _emailError = 'Customer contact email is required';
        isValid = false;
      } else if (!emailRegex.hasMatch(email)) {
        _emailError = 'Enter a valid email address';
        isValid = false;
      } else {
        _emailError = null;
      }

      if (whatsapp.isNotEmpty && whatsapp.length != 10) {
        _whatsappError = 'WhatsApp number must be 10 digits';
        isValid = false;
      } else {
        _whatsappError = null;
      }

      if (website.isNotEmpty &&
          !website.startsWith('http://') &&
          !website.startsWith('https://') &&
          !website.contains('.')) {
        _websiteError = 'Enter a valid website link (e.g. https://mybrand.com)';
        isValid = false;
      } else {
        _websiteError = null;
      }
    });

    return isValid;
  }

  void _handleSaveRegistration() {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _isLoading = false);

      final finalDraft = widget.draft.copyWith(
        businessContactMobile: _businessMobileController.text.trim(),
        businessContactEmail: _businessEmailController.text.trim(),
        whatsappNumber: _whatsappController.text.trim().isNotEmpty
            ? _whatsappController.text.trim()
            : null,
        website: _websiteController.text.trim().isNotEmpty
            ? _websiteController.text.trim()
            : null,
        instagram: _instagramController.text.trim().isNotEmpty
            ? _instagramController.text.trim()
            : null,
        facebook: _facebookController.text.trim().isNotEmpty
            ? _facebookController.text.trim()
            : null,
      );

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => VendorBusinessAddressScreen(draft: finalDraft),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoryLabel =
        widget.draft.customBusinessCategory ?? widget.draft.businessCategory;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: formPageColor,
        title: const Text('Contact Details'),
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
              // Progress (Step 5 of 5)
              const VendorRegistrationProgress(currentStep: 5),

              const SizedBox(height: 20),

              Text(
                'How Can Customers Contact Your Business?',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Configure the public channels shoppers and clients use to reach your business.',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: VendorColors.secondaryText,
                ),
              ),

              const SizedBox(height: 20),

              // Customer Visibility Notice
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.visibility_rounded,
                      size: 16,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Public Channels: These contact details will be showcased on your store profile for order inquiries. Your private owner phone entered in Step 3 remains hidden.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: VendorColors.primaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Business Contact Mobile
              VendorPhoneField(
                label: 'Business Helpline / Order Mobile Number',
                controller: _businessMobileController,
                isRequired: true,
                errorText: _mobileError,
                onChanged: (val) {
                  setState(() {
                    if (_mobileError != null) _mobileError = null;
                    if (_sameAsMobileForWhatsapp) {
                      _whatsappController.text = val;
                    }
                  });
                },
              ),

              const SizedBox(height: 16),

              // Business Contact Email
              VendorTextField(
                label: 'Customer Support Email Address',
                hintText: 'e.g. orders@mybusiness.com',
                controller: _businessEmailController,
                keyboardType: TextInputType.emailAddress,
                isRequired: true,
                errorText: _emailError,
                onChanged: (_) {
                  setState(() {
                    if (_emailError != null) _emailError = null;
                  });
                },
              ),

              const SizedBox(height: 16),

              // WhatsApp Number with Same as Mobile Checkbox
              VendorPhoneField(
                label: 'Customer WhatsApp Number (Optional)',
                controller: _whatsappController,
                isRequired: false,
                errorText: _whatsappError,
                onChanged: (_) {
                  setState(() {
                    if (_whatsappError != null) _whatsappError = null;
                  });
                },
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: _sameAsMobileForWhatsapp,
                      activeColor: VendorColors.primaryOrange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: const BorderSide(
                        color: VendorColors.border,
                        width: 1.4,
                      ),
                      onChanged: (val) {
                        setState(() {
                          _sameAsMobileForWhatsapp = val ?? false;
                          if (_sameAsMobileForWhatsapp) {
                            _whatsappController.text =
                                _businessMobileController.text;
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _sameAsMobileForWhatsapp = !_sameAsMobileForWhatsapp;
                        if (_sameAsMobileForWhatsapp) {
                          _whatsappController.text =
                              _businessMobileController.text;
                        }
                      });
                    },
                    child: Text(
                      'Same as Business Mobile Number',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Website URL (Optional)
              VendorTextField(
                label: 'Official Website (Optional)',
                hintText: 'e.g. https://www.mybusiness.com',
                controller: _websiteController,
                keyboardType: TextInputType.url,
                prefixIcon: Icons.language_rounded,
                errorText: _websiteError,
                onChanged: (_) {
                  setState(() {
                    if (_websiteError != null) _websiteError = null;
                  });
                },
              ),

              const SizedBox(height: 16),

              // Instagram Handle (Optional)
              VendorTextField(
                label: 'Instagram Profile Handle (Optional)',
                hintText: 'e.g. @mybusiness_official',
                controller: _instagramController,
                prefixIcon: Icons.camera_alt_outlined,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 16),

              // Facebook Page (Optional)
              VendorTextField(
                label: 'Facebook Page URL / Handle (Optional)',
                hintText: 'e.g. facebook.com/mybusiness',
                controller: _facebookController,
                prefixIcon: Icons.facebook_outlined,
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 24),

              // Live Customer Visibility Preview Card
              Text(
                'What customers will see',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: VendorColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),
              BusinessContactPreview(
                businessName: widget.draft.businessName,
                category: categoryLabel,
                businessMobile: _businessMobileController.text.trim(),
                businessEmail: _businessEmailController.text.trim(),
                whatsapp: _whatsappController.text.trim(),
                website: _websiteController.text.trim(),
                instagram: _instagramController.text.trim(),
              ),

              const Spacer(),
              const SizedBox(height: 24),

              // Complete CTA
              PrimaryButton(
                text: 'Continue to Business Address',
                isLoading: _isLoading,
                onPressed: _handleSaveRegistration,
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
