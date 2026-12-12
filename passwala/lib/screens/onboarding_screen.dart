import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/feature_flags.dart';
import '../constants/app_colors.dart';
import '../widgets/onboarding_one_illustration.dart';
import '../widgets/onboarding_two_illustration.dart';
import '../widgets/onboarding_three_illustration.dart';
import '../widgets/passwala_logo.dart';
import '../services/api_service.dart';
import 'get_started_screen.dart';

/// Passwala – Screen 02: Onboarding Screen 1
///
/// Introduces Passwala with:
/// - Top: Clean white background with small Passwala brand identity & tagline
/// - Center: Custom vector illustration (central orange location pin + 6 category icons:
///   Shops, Services, Rides, Communication, Shows, Events)
///   Main Heading: "Everything You Need, Near You."
///   Description: "Discover nearby shops, book trusted services, find rides,
///   connect with people and explore shows and events – all in one place."
/// - Bottom: 3 onboarding progress indicators (first active in orange),
///   Primary Button: "Continue →", and Secondary Text Button: "Skip".
class OnboardingScreen extends StatefulWidget {
  final int initialPage;

  const OnboardingScreen({super.key, this.initialPage = 0});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  void _onContinue() {
    if (_currentIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goToGetStarted();
    }
  }

  void _onBack() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _goToGetStarted() {
    ApiService().markOnboardingSeen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const GetStartedScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final bool isDesktop = screenSize.width > 600;

    Widget onboardingBody = Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // --- TOP: Small Passwala Brand Identity ---
            _buildTopBrandHeader(),

            // --- CENTER: Vector Illustration & Messaging Slides ---
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                children: [
                  // Slide 1: Onboarding 1 (Screen 02)
                  _buildOnboardingOne(),

                  // Slide 2: Onboarding 2 (Screen 03)
                  _buildOnboardingTwo(),

                  // Slide 3: Onboarding 3 (Screen 04)
                  _buildOnboardingThree(),
                ],
              ),
            ),

            // --- BOTTOM: Progress Indicators, Primary Continue & Secondary Skip ---
            _buildBottomControls(),
          ],
        ),
      ),
    );

    if (!isDesktop) {
      return onboardingBody;
    }

    // Centered mobile phone frame for wide desktop viewports
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: Container(
          width: 395,
          height: 852,
          margin: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(46),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 40,
                spreadRadius: 2,
                offset: const Offset(0, 16),
              ),
            ],
            border: Border.all(color: const Color(0xFFEDEDED), width: 8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(38),
            child: onboardingBody,
          ),
        ),
      ),
    );
  }

  /// Top Brand Header: Small Passwala brand glyph, name & tagline
  Widget _buildTopBrandHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: PasswalaLogo(isHeader: true),
    );
  }

  /// Screen 02: Onboarding 1 Main Content Layout
  Widget _buildOnboardingOne() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 1),

                    // Custom Vector Illustration:
                    // Central orange location pin surrounded by 6 category icons
                    const Center(
                      child: OnboardingOneIllustration(width: 320, height: 250),
                    ),
                    const SizedBox(height: 26),

                    // Main Heading:
                    // Everything You Need,
                    // Near You.
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.22,
                          letterSpacing: -0.6,
                        ),
                        children: const [
                          TextSpan(text: 'Everything You Need,\n'),
                          TextSpan(
                            text: 'Near You.',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description:
                    // Discover nearby shops, book trusted services, find rides,
                    // connect with people and explore shows and events – all in one place.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        (FeatureFlags.showRides ||
                                FeatureFlags.showCommunity ||
                                FeatureFlags.showMovies)
                            ? 'Discover nearby shops, book trusted services, find rides, connect with people and explore shows and events – all in one place.'
                            : 'Discover nearby shops, book trusted services and explore local events and offers – all in one place.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                          height: 1.50,
                          letterSpacing: -0.15,
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Screen 03: Onboarding 2 Main Content Layout
  Widget _buildOnboardingTwo() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 1),

                    // Custom Vector Illustration:
                    // Smartphone platform composition surrounded by 6 floating service tiles
                    const Center(
                      child: OnboardingTwoIllustration(width: 320, height: 255),
                    ),
                    const SizedBox(height: 26),

                    // Main Heading:
                    // One App.
                    // Endless Possibilities. (highlighted in orange)
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.22,
                          letterSpacing: -0.6,
                        ),
                        children: const [
                          TextSpan(text: 'One App.\n'),
                          TextSpan(
                            text: 'Endless Possibilities.',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description:
                    // Shop nearby, find trusted professionals, book rides,
                    // connect with others and discover entertainment – all without switching between apps.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        (FeatureFlags.showRides ||
                                FeatureFlags.showCommunity ||
                                FeatureFlags.showMovies)
                            ? 'Shop nearby, find trusted professionals, book rides, connect with others and discover entertainment – all without switching between apps.'
                            : 'Shop nearby, find trusted professionals and discover local events – all without switching between apps.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                          height: 1.50,
                          letterSpacing: -0.15,
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Screen 04: Onboarding 3 Main Content Layout
  Widget _buildOnboardingThree() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 1),

                    // Custom Vector Illustration:
                    // Connected neighbourhood ecosystem with central pin with white 'P' symbol
                    const Center(
                      child: OnboardingThreeIllustration(
                        width: 320,
                        height: 255,
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Main Heading:
                    // Everything Closer.
                    // Life Easier. (highlighted in orange)
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.22,
                          letterSpacing: -0.6,
                        ),
                        children: const [
                          TextSpan(text: 'Everything Closer.\n'),
                          TextSpan(
                            text: 'Life Easier.',
                            style: TextStyle(color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Description:
                    // Discover trusted local shops, services, rides and experiences around you.
                    // Passwala brings your neighbourhood closer, making everyday life simpler.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        (FeatureFlags.showRides ||
                                FeatureFlags.showCommunity ||
                                FeatureFlags.showMovies)
                            ? 'Discover trusted local shops, services, rides and experiences around you. Passwala brings your neighbourhood closer, making everyday life simpler.'
                            : 'Discover trusted local shops, services and experiences around you. Passwala brings your neighbourhood closer, making everyday life simpler.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                          height: 1.50,
                          letterSpacing: -0.15,
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Bottom Section: 3 Progress Indicators, Primary Continue Button & Secondary Skip Button
  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Three Onboarding Progress Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              final isActive = _currentIndex == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 7,
                width: isActive ? 28 : 7,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.indicatorInactive,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),

          // Primary Button: "Continue →" (Subtle rounded shape in orange)
          GestureDetector(
            onTap: _onContinue,
            child: Container(
              height: 54,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentIndex == 2 ? 'Get Started' : 'Continue',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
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
          ),
          const SizedBox(height: 6),

          // Secondary Text Button: "Back" on Screen 3, otherwise "Skip"
          TextButton(
            onPressed: _currentIndex == 2 ? _onBack : _goToGetStarted,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: const Size(80, 36),
            ),
            child: Text(
              _currentIndex == 2 ? 'Back' : 'Skip',
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
