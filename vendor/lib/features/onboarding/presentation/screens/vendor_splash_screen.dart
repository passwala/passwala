import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/awning.dart';
import '../../../../core/widgets/shop_mark_glyph.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/widgets/passwala_vendor_brand_logo.dart';
import '../../../../core/api/vendor_api.dart';
import '../../../../core/state/vendor_account.dart';
import 'vendor_welcome_screen.dart';

/// SCREEN 01 – VENDOR SPLASH SCREEN
/// Pixel-accurate brand splash screen featuring the official Passwala Vendor emblem,
/// tagline, and organic orange fluid gradient waves at the base.
class VendorSplashScreen extends StatefulWidget {
  const VendorSplashScreen({super.key});

  @override
  State<VendorSplashScreen> createState() => _VendorSplashScreenState();
}

class _VendorSplashScreenState extends State<VendorSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    VendorApi.wakeServer();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );

    _animController.forward();

    // Saved login → dashboard; otherwise the Welcome screen.
    final restoring = VendorApi.instance.restore();
    _navigationTimer = Timer(const Duration(milliseconds: 2200), () async {
      await restoring;
      if (!mounted) return;
      var profile = VendorApi.instance.profile;
      if (VendorApi.instance.isLoggedIn && profile != null) {
        // Fresh approval state from the server when it answers quickly;
        // the saved one otherwise (the screens check again).
        try {
          profile = await VendorApi.instance.refreshProfile().timeout(
            const Duration(seconds: 6),
          );
        } catch (_) {}
        if (!mounted) return;
        // A 401 during the refresh clears the saved session; in that case
        // fall through to the welcome screen instead of the dashboard.
        if (VendorApi.instance.isLoggedIn) {
          openDashboardFor(context, profile!);
          return;
        }
      }
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 500),
            pageBuilder: (context, animation, secondaryAnimation) =>
                const VendorWelcomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Soft warm glow behind the logo.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.05),
                  radius: 0.9,
                  colors: [VendorColors.lightOrange, Colors.white],
                ),
              ),
            ),
          ),
          // Shop front awning across the top.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(height: top + 26, color: VendorColors.primaryOrange),
                const AwningStrip(height: 46, scallop: 48),
              ],
            ),
          ),
          Positioned(bottom: -40, right: -60, child: _FaintMark(size: 230)),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PasswalaVendorBrandLogo(size: 190),
                    const SizedBox(height: 22),
                    Text(
                      'Your shop, now online',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: VendorColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sell to customers near you on Passwala',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: VendorColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: VendorColors.primaryOrange,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaintMark extends StatelessWidget {
  final double size;

  const _FaintMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.06,
      child: ShopMarkGlyph(size: size, color: VendorColors.primaryOrange),
    );
  }
}
