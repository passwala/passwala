import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/auth_badge_icons.dart';
import '../../../../core/widgets/orange_bottom_wave.dart';
import '../../../../core/widgets/responsive_layout.dart';
import 'vendor_otp_screen.dart';

/// SCREEN 09 – VENDOR FORGOT PASSWORD SCREEN
/// Password recovery initiating an SMS OTP verification with circular lock emblem.
class VendorForgotPasswordScreen extends StatefulWidget {
  const VendorForgotPasswordScreen({super.key});

  @override
  State<VendorForgotPasswordScreen> createState() =>
      _VendorForgotPasswordScreenState();
}

class _VendorForgotPasswordScreenState
    extends State<VendorForgotPasswordScreen> {
  final TextEditingController _mobileController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  void _handleSendOtp() {
    final mobile = _mobileController.text.trim();
    if (mobile.isEmpty) {
      setState(() => _errorMessage = 'Please enter your mobile number');
      return;
    }
    if (mobile.length != 10) {
      setState(
        () => _errorMessage = 'Enter a valid 10-digit registered number',
      );
      return;
    }

    setState(() => _errorMessage = null);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VendorOtpScreen(
          flow: VendorOtpFlow.forgotPassword,
          mobileNumber: mobile,
        ),
      ),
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
      body: Stack(
        children: [
          // Soft Bottom Wave Accent
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: OrangeBottomWave(height: 110, isSubtle: true),
          ),

          // Main Content
          ResponsiveLayout(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),

                  // Circular Lock Emblem
                  const Center(child: AuthLockBadge(size: 88)),

                  const SizedBox(height: 24),

                  // Heading
                  Text(
                    'Forgot Password?',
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
                    'Enter your mobile number\nto receive reset link',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: VendorColors.secondaryText,
                      height: 1.45,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Mobile Number Field
                  TextField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: 'Mobile Number',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: VendorColors.secondaryText.withValues(
                          alpha: 0.7,
                        ),
                      ),
                      prefixIcon: Icon(
                        (!kIsWeb && Platform.isIOS)
                            ? Icons.smartphone_rounded
                            : Icons.phone_android_rounded,
                        size: 20,
                        color: VendorColors.secondaryText,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: VendorColors.primaryOrange,
                          width: 1.5,
                        ),
                      ),
                    ),
                    style: GoogleFonts.poppins(fontSize: 14.5),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _errorMessage!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),

                  // Send OTP Primary Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _handleSendOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: VendorColors.primaryOrange,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(
                        'Send OTP',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Back to Login link
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: RichText(
                        text: TextSpan(
                          text: 'Back to ',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: VendorColors.secondaryText,
                          ),
                          children: [
                            TextSpan(
                              text: 'Login',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: VendorColors.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
