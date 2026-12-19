import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/auth_badge_icons.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/vendor_category_card.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import 'vendor_login_screen.dart';
import '../../../../core/widgets/device_check.dart';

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

  /// Sign-up details sent to the server with the OTP (Create account only).
  final Map<String, dynamic>? registration;

  const VendorOtpScreen({
    super.key,
    required this.flow,
    required this.mobileNumber,
    this.selectedCategory,
    this.vendorName,
    this.email,
    this.draft,
    this.registration,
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

  int _countdown = 60;
  Timer? _timer;
  bool _busy = false;
  bool _resending = false;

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
    setState(() => _countdown = 60);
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

  String get _phone => widget.mobileNumber.replaceAll(RegExp(r'\D'), '');

  Future<void> _resend() async {
    if (_resending || _countdown > 0) return;
    setState(() => _resending = true);
    try {
      await VendorApi.instance.sendOtp(
        _phone,
        purpose: widget.flow == VendorOtpFlow.registration
            ? 'register'
            : 'login',
        registration: widget.registration,
      );
      if (!mounted) return;
      for (final c in _controllers) {
        c.clear();
      }
      _focusNodes.first.requestFocus();
      _startTimer();
      showVendorMessage(context, 'New OTP sent on WhatsApp', error: false);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _handleVerify() async {
    if (_busy) return;
    final code = _controllers.map((c) => c.text).join();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      showVendorMessage(context, 'Enter the 6-digit code');
      return;
    }

    if (widget.flow == VendorOtpFlow.forgotPassword) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const VendorLoginScreen()),
        (route) => false,
      );
      return;
    }

    setState(() => _busy = true);
    try {
      final registration = widget.flow == VendorOtpFlow.registration
          ? widget.registration
          : null;
      final profile = await loginWithDeviceCheck(
        context,
        ({required replaceOtherDevice}) => VendorApi.instance.verifyOtp(
          _phone,
          code,
          registration: registration,
          replaceOtherDevice: replaceOtherDevice,
        ),
      );
      if (!mounted) return;
      openDashboardFor(context, profile);
    } on VendorApiException catch (e) {
      if (mounted) showVendorMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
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
                'Enter the 6 digit code sent on WhatsApp to\n${_formatMobile()}',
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
                onTap: _countdown == 0 && !_resending ? _resend : null,
                child: Text(
                  _resending
                      ? 'Sending...'
                      : _countdown > 0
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
                  onPressed: _busy ? null : _handleVerify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VendorColors.primaryOrange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text(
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
