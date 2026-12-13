import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/state/vendor_session.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/auth_badge_icons.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../dashboard/presentation/screens/vendor_main_dashboard_screen.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import 'vendor_login_screen.dart';
import 'vendor_terms_consent_screen.dart';

enum VendorOtpFlow { login, registration, forgotPassword }

/// SCREEN 07 – VENDOR OTP VERIFICATION SCREEN
/// 6-digit verification interface featuring the security shield badge, masked phone display,
/// 6 individual numeric boxes, countdown timer, and verify action.
class VendorOtpScreen extends StatefulWidget {
  final VendorOtpFlow flow;
  final String mobileNumber;
  final VendorCategoryType? selectedCategory;
  final String? vendorName;
  final String? email;

  /// Filled-in account from the Create account form.
  final VendorRegistrationDraft? draft;

  const VendorOtpScreen({
    super.key,
    required this.flow,
    required this.mobileNumber,
    this.selectedCategory,
    this.vendorName,
    this.email,
    this.draft,
  });

  @override
  State<VendorOtpScreen> createState() => _VendorOtpScreenState();
}

class _VendorOtpScreenState extends State<VendorOtpScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _countdown = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _countdown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown > 0) {
        if (mounted) setState(() => _countdown--);
      } else {
        t.cancel();
      }
    });
  }

  String _formatMobile() {
    final raw = widget.mobileNumber.replaceAll(RegExp(r'\D'), '');
    if (raw.length == 10) {
      return '+91 ${raw.substring(0, 5)} ${raw.substring(5)}';
    }
    return raw.isEmpty ? 'your mobile number' : '+91 $raw';
  }

  void _handleVerify() {
    final code = _controllers.map((c) => c.text).join();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter the 6-digit code',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    // Navigate according to flow
    switch (widget.flow) {
      case VendorOtpFlow.login:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => VendorMainDashboardScreen(
              draft: VendorRegistrationDraft(
                vendorType: VendorSession.instance.type,
                ownerMobile: widget.mobileNumber,
                businessContactMobile: widget.mobileNumber,
              ),
            ),
          ),
          (route) => false,
        );
        break;

      case VendorOtpFlow.registration:
        final draft = widget.draft;
        if (draft != null) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => VendorMainDashboardScreen(draft: draft),
            ),
            (route) => false,
          );
          break;
        }
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => VendorTermsConsentScreen(
              initialName: widget.vendorName,
              initialPhone: widget.mobileNumber,
              initialEmail: widget.email,
            ),
          ),
        );
        break;

      case VendorOtpFlow.forgotPassword:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Password reset verified! Please sign in with your credentials.',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: VendorColors.primaryOrange,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const VendorLoginScreen()),
          (route) => false,
        );
        break;
    }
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              // Shield Icon with Lock & Green Checkmark Badge
              const Center(child: AuthShieldBadge(size: 90)),

              const SizedBox(height: 22),

              // Title
              Text(
                'Verify Your Number',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: VendorColors.primaryText,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Enter the 6 digit code sent to\n${_formatMobile()}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: VendorColors.secondaryText,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 32),

              // 6 OTP Digit Input Boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 48,
                    height: 56,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: VendorColors.primaryText,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                        filled: true,
                        fillColor: const Color(0xFFFFF9F4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: VendorColors.primaryOrange,
                            width: 1.8,
                          ),
                        ),
                      ),
                      onChanged: (val) {
                        if (val.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        } else if (val.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              // Resend OTP Countdown
              InkWell(
                onTap: _countdown == 0 ? _startTimer : null,
                child: Text(
                  _countdown > 0
                      ? 'Resend OTP (00:${_countdown.toString().padLeft(2, '0')})'
                      : 'Resend OTP Now',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _countdown > 0
                        ? VendorColors.primaryOrange
                        : const Color(0xFFFF6B00),
                  ),
                ),
              ),

              const Spacer(),

              // Verify Primary Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _handleVerify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: Text(
                    'Verify',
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
}
