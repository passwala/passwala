import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import '../widgets/otp_verification_illustration.dart';
import 'email_verify_screen.dart';
import 'home_screen.dart';

/// Passwala – Screen 08: OTP Verification Screen
///
/// Features:
/// 1. Header:
///    - Back arrow navigation
///    - Passwala orange P vector logo
///    - Heading: "Verify Your Account" with "Account" highlighted in #FF6B00
///    - Subtitle: "One last step to get started with Passwala."
/// 2. Verification Vector Illustration:
///    - Custom smartphone with verification shield, check symbol & 6 OTP dots
/// 3. Destination Information:
///    - "Enter the 6-digit verification code"
///    - "Code sent to [masked email or mobile number]"
///    - Masked dynamically based on passed data
/// 4. 6-Digit OTP Input:
///    - Six individual input boxes with numeric keyboard
///    - Auto-focus progression, backspace navigation, paste handling
///    - Orange focused border, grey inactive border, error state
/// 5. Resend OTP:
///    - "Didn't receive the code? Resend OTP"
///    - Clear message indicating OTP service is ready for backend integration
/// 6. Verify & Continue Button:
///    - Orange #FF6B00 background, white bold text, height 54px, radius 16px
///    - Frontend validation requiring all 6 digits
///    - Clear message: "OTP verification is not connected yet. Backend integration is required."
///    - Does NOT fake success or navigate to Home Screen
/// 7. Change Destination:
///    - "Wrong email or mobile number? Go Back"
/// 8. Responsive & Desktop Support:
///    - SafeArea, SingleChildScrollView, keyboard avoidance, desktop frame (> 600px)
class VerifyOtpScreen extends StatefulWidget {
  final String? destination;
  final String? fullName;
  final String? devOtp; // only filled by a local test server

  /// From Sign Up: saved to the new account after the phone is verified.
  final String? email;
  final String? password;

  const VerifyOtpScreen({
    super.key,
    this.destination,
    this.fullName,
    this.devOtp,
    this.email,
    this.password,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  @override
  void initState() {
    super.initState();
    final dev = widget.devOtp;
    if (dev != null && dev.length == _controllers.length) {
      for (var i = 0; i < dev.length; i++) {
        _controllers[i].text = dev[i];
      }
    }
  }

  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  final List<FocusNode> _keyboardFocusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );

  String? _inlineError;
  bool _isLoading = false;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    for (var node in _keyboardFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Dynamically mask email or phone number for security
  String _getMaskedDestination() {
    final raw = widget.destination?.trim() ?? '';
    if (raw.isEmpty) {
      return 'your registered mobile or email';
    }

    if (raw.contains('@')) {
      final parts = raw.split('@');
      final user = parts[0];
      final domain = parts.length > 1 ? parts[1] : '';
      if (user.length <= 2) {
        return '${user.isNotEmpty ? user[0] : '*'}***@$domain';
      }
      return '${user[0]}***${user[user.length - 1]}@$domain';
    }

    // The user's own number: show it in full so a typo is easy to spot.
    // (+91 is the country code, not part of the 10 digit number.)
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final ten = digits.substring(digits.length - 10);
      return '+91 ${ten.substring(0, 5)} ${ten.substring(5)}';
    }

    return raw;
  }

  void _onDigitChanged(int index, String value) {
    setState(() => _inlineError = null);

    // Handle 6-digit paste
    if (value.length >= 6) {
      final clean = value.replaceAll(RegExp(r'\D'), '');
      if (clean.length >= 6) {
        for (int i = 0; i < 6; i++) {
          _controllers[i].text = clean[i];
        }
        _focusNodes[5].requestFocus();
        return;
      }
    }

    if (value.isNotEmpty) {
      // Keep only the last typed character
      if (value.length > 1) {
        _controllers[index].text = value.substring(value.length - 1);
        _controllers[index].selection = TextSelection.collapsed(offset: 1);
      }
      // Move to next box
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
  }

  Future<void> _handleVerify() async {
    FocusScope.of(context).unfocus();

    final enteredCode = _controllers.map((c) => c.text.trim()).join();

    if (enteredCode.length < 6) {
      setState(() {
        _inlineError = 'Please enter all 6 digits of the verification code.';
      });
      return;
    }

    setState(() {
      _inlineError = null;
      _isLoading = true;
    });

    final target = widget.destination ?? '';
    final cleanPhone = target.replaceAll(RegExp(r'\D'), '');

    try {
      final res = await ApiService().verifyOtp(
        cleanPhone,
        enteredCode,
        fullName: widget.fullName,
      );
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF25D366),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Account verified! Welcome to Passwala 🎉',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        final email = widget.email?.trim() ?? '';
        Widget next = const HomeScreen();
        if (email.isNotEmpty) {
          // Sign Up gave an email: save it, then verify it by a mailed code.
          final saved = await ApiService().updateProfile(email: email);
          if (!mounted) return;
          if (saved.ok) {
            next = EmailVerifyScreen(
              email: email,
              pendingPassword: widget.password,
              continueToHome: true,
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(saved.error ?? 'Could not save your email.'),
              ),
            );
          }
        }
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => next),
          (route) => false,
        );
      } else {
        setState(() {
          _inlineError =
              res['error'] ??
              'Incorrect verification code. Please check your WhatsApp.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      setState(() {
        _inlineError = 'Verification failed. Please try again.';
      });
    }
  }

  Future<void> _handleResendOtp() async {
    final target = widget.destination ?? '';
    final cleanPhone = target.replaceAll(RegExp(r'\D'), '');

    final res = await ApiService().sendOtp(cleanPhone);
    if (!mounted) return;

    if (res['success'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(
            res['error']?.toString() ?? 'Could not send OTP.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF25D366),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          res['otp'] != null
              ? 'New OTP sent to WhatsApp! (Dev Code: ${res['otp']})'
              : 'New verification OTP sent to your WhatsApp.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final bool isDesktop = screenSize.width > 600;

    Widget screenBody = Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Top Passwala Brand Logo
              Center(
                child: Image.asset(
                  'assets/images/passwala_p_logo.png',
                  width: 72,
                  height: 80,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    width: 50,
                    height: 58,
                    child: CustomPaint(painter: _VerifyLogoPainter()),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // 2. Heading & Subtitle
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                  children: const [
                    TextSpan(text: 'Verify Your '),
                    TextSpan(
                      text: 'Account',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'One last step to get started with Passwala.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 18),

              // 3. Custom Verification Vector Illustration
              const OtpVerificationIllustration(width: 170, height: 140),

              const SizedBox(height: 20),

              // 4. Destination Information
              Text(
                'Enter the 6-digit verification code',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  children: [
                    const TextSpan(text: 'Code sent to '),
                    TextSpan(
                      text: _getMaskedDestination(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // 5. Six Separate OTP Input Boxes
              _buildOtpInputBoxes(),

              // Inline Validation Error Message
              if (_inlineError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _inlineError!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.error,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 6. Resend Code Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code? ",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: _handleResendOtp,
                    child: Text(
                      'Resend OTP',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // 7. Verify & Continue Button
              _buildVerifyButton(),

              const SizedBox(height: 18),

              // 8. Wrong destination? Go back
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                      children: const [
                        TextSpan(text: 'Wrong mobile number? '),
                        TextSpan(
                          text: 'Change Number',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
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
    );

    if (!isDesktop) {
      return screenBody;
    }

    // Centered mobile mock frame on desktop screens
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Container(
          width: 410,
          height: 870,
          margin: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(38),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED), width: 8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: screenBody,
          ),
        ),
      ),
    );
  }

  /// Six Separate OTP Input Boxes with automatic focus & backspace handling
  Widget _buildOtpInputBoxes() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate responsive box width (capped between 44px and 52px)
        final availableWidth = constraints.maxWidth;
        final boxWidth = ((availableWidth - (5 * 10)) / 6).clamp(42.0, 52.0);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            final bool isFocused = _focusNodes[index].hasFocus;
            final bool isFilled = _controllers[index].text.isNotEmpty;
            final bool hasError = _inlineError != null;

            Color borderColor;
            if (hasError) {
              borderColor = AppColors.error;
            } else if (isFocused) {
              borderColor = AppColors.primary;
            } else if (isFilled) {
              borderColor = AppColors.primary.withValues(alpha: 0.6);
            } else {
              borderColor = const Color(0xFFEDEDED);
            }

            return SizedBox(
              width: boxWidth,
              height: 56,
              child: KeyboardListener(
                focusNode: _keyboardFocusNodes[index],
                onKeyEvent: (event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.backspace) {
                    if (_controllers[index].text.isEmpty && index > 0) {
                      _focusNodes[index - 1].requestFocus();
                      _controllers[index - 1].clear();
                    }
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: borderColor,
                      width: isFocused || hasError ? 1.6 : 1.2,
                    ),
                    boxShadow: [
                      if (isFocused)
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Center(
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: GoogleFonts.poppins(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        counterText: '',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) => _onDigitChanged(index, value),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  /// Primary Action: "Verify & Continue"
  Widget _buildVerifyButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleVerify,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Verify & Continue',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }
}

/// Stylized Passwala Logo Painter for Verification Header
class _VerifyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF9426), Color(0xFFFF6B00), Color(0xFFFF4800)],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final paint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path();
    path.moveTo(w * 0.22, h * 0.90);
    path.quadraticBezierTo(w * 0.16, h * 0.90, w * 0.16, h * 0.82);
    path.lineTo(w * 0.16, h * 0.22);
    path.quadraticBezierTo(w * 0.16, h * 0.08, w * 0.36, h * 0.08);
    path.lineTo(w * 0.64, h * 0.08);
    path.cubicTo(w * 0.98, h * 0.08, w * 0.98, h * 0.58, w * 0.64, h * 0.58);
    path.lineTo(w * 0.40, h * 0.58);
    path.quadraticBezierTo(w * 0.40, h * 0.78, w * 0.58, h * 0.86);
    path.quadraticBezierTo(w * 0.62, h * 0.90, w * 0.54, h * 0.92);
    path.quadraticBezierTo(w * 0.32, h * 0.92, w * 0.22, h * 0.90);
    path.close();

    final innerPath = Path();
    innerPath.moveTo(w * 0.38, h * 0.25);
    innerPath.lineTo(w * 0.58, h * 0.25);
    innerPath.cubicTo(
      w * 0.74,
      h * 0.25,
      w * 0.74,
      h * 0.42,
      w * 0.58,
      h * 0.42,
    );
    innerPath.lineTo(w * 0.38, h * 0.42);
    innerPath.close();

    final glyphPath = Path.combine(PathOperation.difference, path, innerPath);
    canvas.drawPath(glyphPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
