import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../widgets/get_started_hero_illustration.dart';
import '../widgets/passwala_logo.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

/// Passwala – Screen 05: Get Started Screen
///
/// Features:
/// 1. Top Section:
///    - Passwala stylized orange 'P' logo
///    - Passwala brand name
///    - Tagline: "Near You • For Everything"
/// 2. Hero Section:
///    - Custom vector hero illustration (smartphone with Passwala P symbol,
///      nearby shop, service, ride, and event floating badges, soft orange accents).
/// 3. Welcome Text:
///    - Heading: "Welcome to Passwala" with "Passwala" highlighted in #FF6B00
///    - Description: "Your neighbourhood, your services, your experiences —
///      everything you need, just around the corner."
/// 4. Primary Action:
///    - "Login" button (Orange background, white bold text, height 54px, border radius 16px)
///    - Navigates to [SignInScreen]
/// 5. Secondary Action:
///    - "Create Account" button (White background, orange border, orange text, height 54px, border radius 16px)
///    - Navigates to [SignUpScreen]
/// 6. Footer Text:
///    - "By continuing, you agree to our Terms of Service and Privacy Policy."
class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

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

    Widget screenContent = Scaffold(
      backgroundColor: Colors.white,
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // 1. Top Brand Header
                        _buildTopBrandHeader(),

                        const Spacer(flex: 2),

                        // 2. Custom Hero Illustration
                        const Center(
                          child: GetStartedHeroIllustration(
                            width: 320,
                            height: 230,
                          ),
                        ),

                        const Spacer(flex: 2),

                        // 3. Welcome Heading & Description
                        _buildWelcomeText(),

                        const Spacer(flex: 3),

                        // 4. Primary & Secondary Action Buttons
                        _buildActionButtons(context),

                        const SizedBox(height: 16),

                        // 5. Terms & Privacy Policy Footer
                        _buildFooter(),

                        const SizedBox(height: 14),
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
      return screenContent;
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
            child: screenContent,
          ),
        ),
      ),
    );
  }

  /// Top Brand Header: Small Passwala brand glyph, name & tagline
  Widget _buildTopBrandHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(8, 14, 8, 4),
      child: PasswalaLogo(isHeader: true),
    );
  }

  /// Welcome Heading and Description
  Widget _buildWelcomeText() {
    return Column(
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.25,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Welcome to '),
              TextSpan(
                text: 'Passwala',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Your neighbourhood, your services, your experiences — everything you need, just around the corner.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  /// Primary ("Login") and Secondary ("Create Account") Action Buttons
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Primary Button: "Login" (Orange background, white bold text, height 54px, radius 16px)
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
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
        const SizedBox(height: 12),

        // Secondary Button: "Create Account" (White background, orange border, orange text, height 54px, radius 16px)
        SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton(
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SignUpScreen()));
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Create Account',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Clean, subtle footer text
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
          children: const [
            TextSpan(text: 'By continuing, you agree to our '),
            TextSpan(
              text: 'Terms of Service',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: ' and '),
            TextSpan(
              text: 'Privacy Policy',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: '.'),
          ],
        ),
      ),
    );
  }
}
