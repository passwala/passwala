import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';
import '../widgets/google_auth_sheet.dart';
import '../widgets/google_logo.dart';
import '../widgets/whatsapp_logo.dart';
import 'get_started_screen.dart';
import 'home_screen.dart';
import 'sign_up_screen.dart';
import '../constants/feature_flags.dart';

/// Passwala – Screen 06: Login Screen
///
/// Features:
/// 1. Top Header:
///    - Back arrow to GetStartedScreen
///    - Crisp Passwala orange P vector logo
///    - Heading: "Welcome Back!" with "Back!" in #FF6B00
///    - Subtitle: "Login to continue exploring everything near you."
/// 2. Login Mode Switcher:
///    - Tab 1: "WhatsApp OTP" (Instant phone verification via WhatsApp)
///    - Tab 2: "Email Login" (Email + password authentication)
/// 3. WhatsApp OTP Login Flow:
///    - Indian +91 mobile number input with validation
///    - Send WhatsApp OTP action via ApiService
///    - 6-digit OTP verification boxes with auto-advance and backspace handling
///    - Resend OTP countdown timer
///    - Verified session creation and immediate navigation to HomeScreen
/// 4. Email & Password Flow:
///    - Email Address field with regex validation
///    - Password field with show/hide toggle
///    - Forgot Password recovery prompt
/// 5. Google Sign-In & Create Account Navigation
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();

  // Mode: 'whatsapp' (default) or 'email'
  String _selectedAuthMode = 'whatsapp';

  // Email form controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;
  bool _isEmailLoading = false;

  // Phone / WhatsApp OTP controllers
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool _otpSent = false;
  bool _isSendingOtp = false;
  bool _slowSend = false;
  Timer? _slowTimer;
  bool _isVerifyingOtp = false;
  int _resendCountdown = 45;
  Timer? _resendTimer;
  String? _phoneError;
  String? _otpError;
  String? _mockOtp;

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    ApiService().wakeServer();
    _phoneFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _slowTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();

    _phoneController.dispose();
    _phoneFocusNode.dispose();
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendCountdown = 45);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  /// The number has no account (new, or its account was deleted): it has
  /// to be created with Sign up first.
  Future<void> _offerSignUp() async {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('no-account-dialog'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'No account with this number',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Text(
          'Create your Passwala account first. After that you can log in with this number.',
          style: GoogleFonts.poppins(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            key: const Key('go-sign-up'),
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Create account'),
          ),
        ],
      ),
    );
    if (go == true && mounted) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const SignUpScreen()));
    }
  }

  // ── Send WhatsApp OTP ──────────────────────────────────────────────────────
  Future<void> _handleSendWhatsAppOtp() async {
    FocusScope.of(context).unfocus();
    final cleanPhone = _phoneController.text.trim().replaceAll(
      RegExp(r'\D'),
      '',
    );

    if (cleanPhone.length != 10) {
      setState(() {
        _phoneError = 'Please enter a valid 10-digit mobile number';
      });
      return;
    }

    setState(() {
      _phoneError = null;
      _isSendingOtp = true;
      _slowSend = false;
    });
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _isSendingOtp) setState(() => _slowSend = true);
    });

    try {
      final result = await ApiService().sendOtp(cleanPhone);
      _slowTimer?.cancel();
      if (!mounted) return;
      setState(() => _isSendingOtp = false);

      if (result['success'] == true) {
        setState(() {
          _otpSent = true;
          _otpError = null;
          _mockOtp = result['otp']?.toString();
        });
        _startResendTimer();

        // Auto-fill dev/mock OTP if returned for seamless local testing
        if (_mockOtp != null && _mockOtp!.length == 6) {
          for (int i = 0; i < 6; i++) {
            _otpControllers[i].text = _mockOtp![i];
          }
        }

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
                    _mockOtp != null
                        ? 'WhatsApp OTP sent! (Dev Code: $_mockOtp)'
                        : 'WhatsApp OTP sent successfully to +91 $cleanPhone',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 4),
          ),
        );

        // Auto-focus first OTP box if not auto-filled
        if (_mockOtp == null && _otpFocusNodes.isNotEmpty) {
          Future.delayed(const Duration(milliseconds: 150), () {
            if (mounted) _otpFocusNodes[0].requestFocus();
          });
        }
      } else {
        setState(() {
          _phoneError =
              result['error'] ??
              'Failed to send WhatsApp OTP. Please try again.';
        });
        if (result['code'] == 'NO_ACCOUNT') _offerSignUp();
      }
    } catch (_) {
      _slowTimer?.cancel();
      if (!mounted) return;
      setState(() => _isSendingOtp = false);
      setState(() {
        _phoneError =
            'Could not connect to service. Please check your connection.';
      });
    }
  }

  // ── Verify WhatsApp OTP ────────────────────────────────────────────────────
  Future<void> _handleVerifyWhatsAppOtp() async {
    FocusScope.of(context).unfocus();
    final enteredOtp = _otpControllers.map((c) => c.text.trim()).join();

    if (enteredOtp.length < 6) {
      setState(() {
        _otpError = 'Please enter all 6 digits of the OTP code';
      });
      return;
    }

    final cleanPhone = _phoneController.text.trim().replaceAll(
      RegExp(r'\D'),
      '',
    );

    setState(() {
      _otpError = null;
      _isVerifyingOtp = true;
    });

    try {
      final res = await ApiService().verifyOtp(cleanPhone, enteredOtp);
      if (!mounted) return;
      setState(() => _isVerifyingOtp = false);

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
                    'Phone verified! Welcome to Passwala',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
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

        // Immediate transition to Home Screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      } else {
        setState(() {
          _otpError = res['error'] ?? 'Incorrect OTP code. Please try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isVerifyingOtp = false);
      setState(() {
        _otpError = 'Verification failed. Please try again.';
      });
    }
  }

  void _handleChangePhoneNumber() {
    _resendTimer?.cancel();
    setState(() {
      _otpSent = false;
      _otpError = null;
      for (var c in _otpControllers) {
        c.clear();
      }
    });
  }

  // ── Email Login Handler ────────────────────────────────────────────────────
  /// Real login on the server: the account must exist and the password must
  /// match. Nothing is logged in on the phone alone.
  Future<void> _handleEmailLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;

    setState(() => _isEmailLoading = true);
    final result = await ApiService().loginWithEmail(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _isEmailLoading = false);

    if (result['success'] != true) {
      final noAccount = result['status'] == 404;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF171717),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          content: Text(
            result['error']?.toString() ?? 'Login failed. Please try again.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          action: noAccount
              ? SnackBarAction(
                  label: 'Sign Up',
                  textColor: AppColors.primary,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                  ),
                )
              : null,
        ),
      );
      return;
    }

    final user = Map<String, dynamic>.from(result['user'] as Map);
    final name = (user['displayName'] ?? user['name'] ?? '').toString();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        content: Text(
          name.isEmpty ? 'Welcome back!' : 'Welcome back, $name!',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  /// No email reset service yet: the WhatsApp OTP login is the way back in.
  void _handleForgotPassword() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Forgot password?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Text(
          'Log in with WhatsApp OTP on your registered number, then set a new '
          'password in Profile → Set Password.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _selectedAuthMode = 'whatsapp');
            },
            child: Text(
              'Use WhatsApp OTP',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleGoogleSignIn() {
    GoogleAuthSheet.startSignIn(context);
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
          onPressed: () {
            if (_otpSent) {
              _handleChangePhoneNumber();
            } else if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const GetStartedScreen()),
              );
            }
          },
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),

                        // 1. Passwala Brand Logo
                        Center(
                          child: Image.asset(
                            'assets/images/passwala_p_logo.png',
                            width: 64,
                            height: 64,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                SizedBox(
                                  width: 50,
                                  height: 58,
                                  child: CustomPaint(
                                    painter: _LoginLogoPainter(),
                                  ),
                                ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 2. Heading & Subtitle
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                            children: const [
                              TextSpan(text: 'Welcome '),
                              TextSpan(
                                text: 'Back!',
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Login to continue exploring everything near you.',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // 3. Login Mode Switcher (WhatsApp OTP vs Email)
                        _buildModeSwitcher(),

                        const SizedBox(height: 22),

                        // 4. Mode-Specific Content
                        if (_selectedAuthMode == 'whatsapp')
                          _buildWhatsAppOtpSection()
                        else
                          _buildEmailSection(),

                        const SizedBox(height: 24),

                        if (FeatureFlags.showGoogleLogin &&
                            GoogleAuthService.isConfiguredForCurrentPlatform) ...[
                          // 5. Divider: "OR CONTINUE WITH"
                          _buildDivider(),

                          const SizedBox(height: 20),

                          // 6. Google Sign-In Button
                          _buildGoogleButton(),
                        ],

                        const Spacer(),

                        const SizedBox(height: 24),

                        // 7. Register Navigation
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SignUpScreen(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: RichText(
                                text: TextSpan(
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.5,
                                    color: AppColors.textSecondary,
                                  ),
                                  children: const [
                                    TextSpan(text: "Don't have an account? "),
                                    TextSpan(
                                      text: 'Create Account',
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
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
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

  // ── Mode Switcher Tab ──────────────────────────────────────────────────────
  Widget _buildModeSwitcher() {
    final bool isWhatsApp = _selectedAuthMode == 'whatsapp';

    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lightOrange,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildModeTab(
            mode: 'whatsapp',
            label: 'WhatsApp OTP',
            isSelected: isWhatsApp,
            icon: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isWhatsApp ? Colors.white : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: const WhatsAppLogo(size: 18),
            ),
          ),
          const SizedBox(width: 4),
          _buildModeTab(
            mode: 'email',
            label: 'Email Login',
            isSelected: !isWhatsApp,
            icon: Icon(
              Icons.mail_outline_rounded,
              size: 18,
              color: !isWhatsApp ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String mode,
    required String label,
    required bool isSelected,
    required Widget icon,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_selectedAuthMode != mode) {
            setState(() => _selectedAuthMode = mode);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── WhatsApp OTP Section ───────────────────────────────────────────────────
  Widget _buildWhatsAppOtpSection() {
    if (!_otpSent) {
      // Step 1: Mobile Phone Number Input
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('Phone Number'),
          const SizedBox(height: 6),
          _buildPhoneInputField(),
          if (_phoneError != null) ...[
            const SizedBox(height: 6),
            Text(
              _phoneError!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFEDD5)),
            ),
            child: Row(
              children: [
                const WhatsAppLogo(size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'We will send a 6-digit WhatsApp OTP verification code.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: const Color(0xFFC2410C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _buildSendOtpButton(),
        ],
      );
    }

    // Step 2: 6-Digit OTP Verification Screen
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Verified Target Pill
        _buildTargetPhonePill(),
        const SizedBox(height: 20),

        _buildFieldLabel('Enter 6-Digit WhatsApp OTP'),
        const SizedBox(height: 10),

        // 6 Distinct OTP Input Boxes
        _buildSixOtpBoxes(),

        if (_otpError != null) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              _otpError!,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Resend Timer Row
        _buildResendOtpRow(),

        const SizedBox(height: 22),

        // Verify & Login Button
        _buildVerifyOtpButton(),
      ],
    );
  }

  /// Phone input with Indian Flag +91 country code prefix
  Widget _buildPhoneInputField() {
    final bool hasFocus = _phoneFocusNode.hasFocus;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _phoneError != null
              ? AppColors.error
              : (hasFocus ? AppColors.primary : const Color(0xFFEDEDED)),
          width: hasFocus ? 1.8 : 1.2,
        ),
        boxShadow: hasFocus
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          // Country prefix pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: hasFocus
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : const Color(0xFFEDEDED),
                  width: 1.2,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🇮🇳', style: GoogleFonts.poppins(fontSize: 18)),
                const SizedBox(width: 6),
                Text(
                  '+91',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          // 10-digit input field
          Expanded(
            child: TextField(
              controller: _phoneController,
              focusNode: _phoneFocusNode,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onSubmitted: (_) => _handleSendWhatsAppOtp(),
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Enter 10-digit number',
                counterText: '',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  letterSpacing: 0,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Send OTP Button
  Widget _buildSendOtpButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSendOtpButtonOnly(),
        if (_isSendingOtp && _slowSend)
          Padding(
            key: const Key('otp-slow-note'),
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.hourglass_top_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Waking up the server, your OTP is on the way…',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSendOtpButtonOnly() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isSendingOtp ? null : _handleSendWhatsAppOtp,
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
        child: _isSendingOtp
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const WhatsAppLogo(size: 20),
                  const SizedBox(width: 10),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Send WhatsApp OTP',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ],
              ),
      ),
    );
  }

  /// Target Phone number pill with Change action
  Widget _buildTargetPhonePill() {
    final phone = _phoneController.text.trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFEDD5)),
      ),
      child: Row(
        children: [
          const WhatsAppLogo(size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WhatsApp code sent to',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFEA580C),
                  ),
                ),
                Text(
                  '+91 $phone',
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _handleChangePhoneNumber,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFD8B2)),
              ),
              child: Text(
                'Change',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 6 Distinct OTP Input Boxes with automatic progression and backspace handling
  Widget _buildSixOtpBoxes() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 48,
          height: 56,
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace) {
                if (_otpControllers[index].text.isEmpty && index > 0) {
                  _otpFocusNodes[index - 1].requestFocus();
                  _otpControllers[index - 1].clear();
                }
              }
            },
            child: TextField(
              controller: _otpControllers[index],
              focusNode: _otpFocusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 1,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: _otpControllers[index].text.isNotEmpty
                    ? const Color(0xFFFFF7ED)
                    : Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFEDEDED),
                    width: 1.2,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: _otpControllers[index].text.isNotEmpty
                        ? AppColors.primary
                        : const Color(0xFFEDEDED),
                    width: 1.4,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2.0,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value.length > 1) {
                  // Handle potential paste
                  final clean = value.replaceAll(RegExp(r'\D'), '');
                  for (int i = 0; i < clean.length && (index + i) < 6; i++) {
                    _otpControllers[index + i].text = clean[i];
                  }
                  final next = (index + clean.length).clamp(0, 5);
                  _otpFocusNodes[next].requestFocus();
                  setState(() {});
                  return;
                }

                if (value.isNotEmpty) {
                  if (index < 5) {
                    _otpFocusNodes[index + 1].requestFocus();
                  } else {
                    _otpFocusNodes[index].unfocus();
                    _handleVerifyWhatsAppOtp();
                  }
                }
                setState(() {});
              },
            ),
          ),
        );
      }),
    );
  }

  /// Resend OTP Row
  Widget _buildResendOtpRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_resendCountdown > 0)
          Text(
            'Resend code on WhatsApp in ${_resendCountdown}s',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          )
        else
          Row(
            children: [
              Text(
                "Didn't receive the code? ",
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              GestureDetector(
                onTap: _isSendingOtp ? null : _handleSendWhatsAppOtp,
                child: Text(
                  'Resend via WhatsApp',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Verify OTP Button
  Widget _buildVerifyOtpButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isVerifyingOtp ? null : _handleVerifyWhatsAppOtp,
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
        child: _isVerifyingOtp
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Verify & Login',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ── Email Section ──────────────────────────────────────────────────────────
  Widget _buildEmailSection() {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('Email Address'),
          const SizedBox(height: 6),
          _buildEmailField(),

          const SizedBox(height: 18),

          _buildFieldLabel('Password'),
          const SizedBox(height: 6),
          _buildPasswordField(),

          const SizedBox(height: 10),

          // Forgot Password Link
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: _handleForgotPassword,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Forgot Password?',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          _buildEmailLoginButton(),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      focusNode: _emailFocusNode,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) {
          return 'Please enter your email address';
        }
        if (!_emailRegex.hasMatch(trimmed)) {
          return 'Please enter a valid email address';
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: 'Enter your email address',
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textMuted,
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(
          Icons.mail_outline_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEDEDED), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEDEDED), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
        errorStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.error,
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _handleEmailLogin(),
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: 'Enter your password',
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textMuted,
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEDEDED), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEDEDED), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
        errorStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.error,
        ),
      ),
    );
  }

  Widget _buildEmailLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isEmailLoading ? null : _handleEmailLogin,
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
        child: _isEmailLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Login',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFEDEDED), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'OR CONTINUE WITH',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.7,
            ),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFEDEDED), thickness: 1)),
      ],
    );
  }

  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: _handleGoogleSignIn,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          side: const BorderSide(color: Color(0xFFEDEDED), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const GoogleLogo(size: 20),
            const SizedBox(width: 12),
            Text(
              'Continue with Google',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fallback painter for brand logo
class _LoginLogoPainter extends CustomPainter {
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
