import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/passwala_brand_mark.dart';
import '../widgets/passwala_splash_scenery.dart';
import '../services/api_service.dart';
import 'get_started_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

/// Passwala – Screen 01: Splash Screen
///
/// Features:
/// - 100% Crisp Vector Visual Identity (Zero pixelation/blur)
/// - Top-left vibrant organic orange gradient curve & ambient concentric rings
/// - Central 3D Ribbon 'P' with integrated location pin and winding road
/// - Official Passwala wordmark with directional arrow and "Near You • For Everything" tagline
/// - City skyline silhouette with needle tower, autumn trees, and winding highway
/// - Smooth animated loading indicator & "Loading..." label
/// - Automatic smooth navigation to OnboardingScreen after 2.8s
/// - Responsive support for both native mobile screens and desktop framing
class SplashScreen extends StatefulWidget {
  final bool autoNavigate;

  const SplashScreen({super.key, this.autoNavigate = true});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navTimer;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    // Transparent status bar for edge-to-edge experience
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    // Start waking the server now, so login and OTP are quick later.
    ApiService().wakeServer();

    // Automatically navigate to OnboardingScreen after 2.8 seconds
    if (widget.autoNavigate) {
      _navTimer = Timer(const Duration(milliseconds: 2800), () {
        if (mounted) {
          _navigateToOnboarding();
        }
      });
    }
  }

  Future<void> _navigateToOnboarding() async {
    if (_isNavigating) return;
    _isNavigating = true;
    _navTimer?.cancel();

    final api = ApiService();
    final Widget next;
    if (await api.isLoggedIn()) {
      next = const HomeScreen();
    } else if (await api.hasSeenOnboarding()) {
      next = const GetStartedScreen();
    } else {
      next = const OnboardingScreen();
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => next,
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final bool isDesktop = screenSize.width > 600;
    final landscapeHeight = screenSize.height * 0.44;

    Widget splashBody = Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _navigateToOnboarding,
          child: SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Top Decorative Ambient Curves (Vector)
                const Positioned.fill(child: PasswalaTopDecorations()),

                // 2. Bottom Scenic Vector Landscape with skyline and road
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: PasswalaLandscape(height: landscapeHeight),
                ),

                // 3. Central Brand Identity: High-Res Logo + Wordmark + Tagline
                Positioned(
                  top: screenSize.height * 0.22,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/passwala_logo.png',
                          width: 140,
                          height: 140,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const PasswalaLogoMark(size: 140),
                        ),
                        const SizedBox(height: 8),
                        const PasswalaTagline(fontSize: 13),
                      ],
                    ),
                  ),
                ),

                // 4. Smooth Loading Indicator positioned near bottom
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: mediaQuery.padding.bottom + 36,
                  child: const PasswalaLoadingIndicator(),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!isDesktop) {
      return splashBody;
    }

    // Centered mobile mockup frame on desktop screens (> 600px)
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
            child: splashBody,
          ),
        ),
      ),
    );
  }
}
