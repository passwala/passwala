import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/google_auth_sheet.dart';
import '../widgets/google_logo.dart';
import '../constants/feature_flags.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';
import 'get_started_screen.dart';
import 'login_screen.dart';
import 'verify_otp_screen.dart';

/// Passwala – Screen 07: Register Screen (Create Account)
///
/// Features:
/// 1. Top Header:
///    - Back arrow to GetStartedScreen (or previous screen)
///    - Passwala orange P vector logo
///    - Heading: "Create Account" with "Account" highlighted in #FF6B00
///    - Subtitle: "Join Passwala and explore everything near you."
/// 2. Registration Form:
///    - Full Name (person icon, required validation)
///    - Email Address (mail icon, email keyboard, regex format validation)
///    - Mobile Number (+91 country code, phone icon, 10-digit Indian number validation)
///    - Password (lock icon, hidden by default, show/hide toggle, min 8 chars)
///    - Confirm Password (lock icon, hidden by default, show/hide toggle, match validation)
///    - White background, light grey border (#E5E5E5), 16px corner radius,
///      clean focused (#FF6B00) & error states.
/// 3. Terms & Conditions Checkbox:
///    - Active orange checkbox
///    - "I agree to the Terms of Service and Privacy Policy"
///    - Required for submission with inline validation
/// 4. Create Account Button:
///    - Label: "Create Account"
///    - Orange #FF6B00 background, white bold text, height 54px, radius 16px
///    - Frontend form validation with clean inline messages
///    - Backend-ready status notification (does not fake user registration)
/// 5. Login Navigation:
///    - "Already have an account? Login" (highlighted in orange)
///    - Navigates to existing [LoginScreen]
/// 6. Responsive Layout:
///    - SafeArea, keyboard overflow protection, SingleChildScrollView
///    - Desktop frame preview container (> 600px)
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  bool _termsError = false;
  bool _isLoading = false;

  // Regular expression for standard email format validation
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  void _handleCreateAccount() {
    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    final bool isFormValid = _formKey.currentState?.validate() ?? false;

    if (!_agreedToTerms) {
      setState(() => _termsError = true);
    } else {
      setState(() => _termsError = false);
    }

    if (isFormValid && _agreedToTerms) {
      setState(() => _isLoading = true);

      final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
      ApiService()
          .sendOtp(
            phone,
            purpose: 'signup',
            email: _emailController.text.trim(),
          )
          .then((result) {
        if (!mounted) return;
        setState(() => _isLoading = false);

        if (result['success'] != true) {
          final exists = result['code'] == 'ACCOUNT_EXISTS' ||
              result['code'] == 'EMAIL_EXISTS';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: exists ? 6 : 4),
              content: Text(
                result['error']?.toString() ?? 'Could not send OTP.',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
              action: exists
                  ? SnackBarAction(
                      label: 'LOG IN',
                      textColor: Colors.white,
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      ),
                    )
                  : null,
            ),
          );
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VerifyOtpScreen(
              destination: '+91 $phone',
              fullName: _nameController.text.trim(),
              devOtp: result['otp']?.toString(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          ),
        );
      });
    }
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
            if (Navigator.of(context).canPop()) {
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
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),

                // 1. Passwala Brand Logo
                Center(
                  child: Image.asset(
                    'assets/images/passwala_p_logo.png',
                    width: 64,
                    height: 64,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => SizedBox(
                      width: 50,
                      height: 58,
                      child: CustomPaint(painter: _RegisterLogoPainter()),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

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
                      TextSpan(text: 'Create '),
                      TextSpan(
                        text: 'Account',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Join Passwala and explore everything near you.',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 26),

                // 3. Full Name
                _buildFieldLabel('Full Name'),
                const SizedBox(height: 6),
                _buildFullNameField(),

                const SizedBox(height: 16),

                // 4. Email Address
                _buildFieldLabel('Email Address'),
                const SizedBox(height: 6),
                _buildEmailField(),

                const SizedBox(height: 16),

                // 5. Mobile Number (+91)
                _buildFieldLabel('Mobile Number'),
                const SizedBox(height: 6),
                _buildPhoneField(),

                const SizedBox(height: 16),

                // 6. Password
                _buildFieldLabel('Password'),
                const SizedBox(height: 6),
                _buildPasswordField(),

                const SizedBox(height: 16),

                // 7. Confirm Password
                _buildFieldLabel('Confirm Password'),
                const SizedBox(height: 6),
                _buildConfirmPasswordField(),

                const SizedBox(height: 16),

                // 8. Terms & Conditions Checkbox
                _buildTermsCheckbox(),

                const SizedBox(height: 24),

                // 9. Create Account Button
                _buildCreateAccountButton(),

                const SizedBox(height: 20),

                if (FeatureFlags.showGoogleLogin &&
                    GoogleAuthService.isConfiguredForCurrentPlatform) ...[
                  // 10. Divider: "OR CONTINUE WITH"
                  _buildDivider(),

                  const SizedBox(height: 16),

                  // 11. Google Sign-In Button
                  _buildGoogleButton(),
                ],

                const SizedBox(height: 24),

                // 12. Login Navigation
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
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
                            TextSpan(text: 'Already have an account? '),
                            TextSpan(
                              text: 'Login',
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

                const SizedBox(height: 24),
              ],
            ),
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

  /// Clean field label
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

  /// 1. Full Name Input
  Widget _buildFullNameField() {
    return TextFormField(
      controller: _nameController,
      focusNode: _nameFocusNode,
      keyboardType: TextInputType.name,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) {
          return 'Enter your full name';
        }
        if (trimmed.length < 2) {
          return 'Full name must be at least 2 characters';
        }
        return null;
      },
      decoration: _buildInputDecoration(
        hintText: 'Enter your full name',
        prefixIcon: Icons.person_outline_rounded,
      ),
    );
  }

  /// 2. Email Address Input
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
          return 'Enter your email address';
        }
        if (!_emailRegex.hasMatch(trimmed)) {
          return 'Please enter a valid email address';
        }
        return null;
      },
      decoration: _buildInputDecoration(
        hintText: 'Enter your email address',
        prefixIcon: Icons.mail_outline_rounded,
      ),
    );
  }

  /// 3. Mobile Number Input with +91 country prefix
  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      focusNode: _phoneFocusNode,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      maxLength: 10,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) {
          return 'Enter your mobile number';
        }
        final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
        if (digitsOnly.length != 10) {
          return 'Please enter a 10-digit mobile number';
        }
        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digitsOnly)) {
          return 'Please enter a valid Indian number starting with 6-9';
        }
        return null;
      },
      decoration: InputDecoration(
        counterText: '',
        hintText: 'Enter your mobile number',
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textMuted,
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Container(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                '+91',
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(width: 1, height: 20, color: const Color(0xFFEDEDED)),
            ],
          ),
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

  /// 4. Password Input
  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.next,
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Create a password';
        }
        if (value.length < 8) {
          return 'Password must be at least 8 characters';
        }
        if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
            !RegExp(r'\d').hasMatch(value)) {
          return 'Use at least one letter and one number';
        }
        return null;
      },
      decoration: _buildInputDecoration(
        hintText: 'Create a password',
        prefixIcon: Icons.lock_outline_rounded,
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
      ),
    );
  }

  /// 5. Confirm Password Input
  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocusNode,
      obscureText: _obscureConfirmPassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _handleCreateAccount(),
      style: GoogleFonts.poppins(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Confirm your password';
        }
        if (value != _passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
      decoration: _buildInputDecoration(
        hintText: 'Confirm your password',
        prefixIcon: Icons.lock_outline_rounded,
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 20,
            color: AppColors.textSecondary,
          ),
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
      ),
    );
  }

  /// Reusable input decoration matching the design system
  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 14,
        color: AppColors.textMuted,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(prefixIcon, size: 20, color: AppColors.textSecondary),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
    );
  }

  /// 8. Terms & Conditions Checkbox
  Widget _buildTermsCheckbox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _agreedToTerms,
                activeColor: AppColors.primary,
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                side: BorderSide(
                  color: _termsError
                      ? AppColors.error
                      : const Color(0xFFD4D4D4),
                  width: 1.5,
                ),
                onChanged: (value) {
                  setState(() {
                    _agreedToTerms = value ?? false;
                    if (_agreedToTerms) {
                      _termsError = false;
                    }
                  });
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _agreedToTerms = !_agreedToTerms;
                    if (_agreedToTerms) {
                      _termsError = false;
                    }
                  });
                },
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                    children: const [
                      TextSpan(text: 'I agree to the '),
                      TextSpan(
                        text: 'Terms of Service',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_termsError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 34),
            child: Text(
              'Please accept the Terms of Service and Privacy Policy to continue',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _handleGoogleSignIn() {
    GoogleAuthSheet.startSignIn(context);
  }

  /// Divider with "OR CONTINUE WITH"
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

  /// Google Sign-In Button with 16px corner radius and official vector Google 'G'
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

  /// 9. Create Account Button
  Widget _buildCreateAccountButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleCreateAccount,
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
                'Create Account',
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

/// Stylized Passwala Logo Painter for Register Header
class _RegisterLogoPainter extends CustomPainter {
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
