import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/onboarding_illustration.dart';
import '../../../../core/widgets/responsive_layout.dart';
import 'vendor_benefits_screen.dart';
import 'vendor_get_started_screen.dart';

/// SCREEN 03 – VENDOR INTRODUCTION SCREEN
/// Introduction highlighting retail, service, and event growth with authentic 3D growth illustration.
class VendorIntroductionScreen extends StatelessWidget {
  const VendorIntroductionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(
        showAmbientGlow: true,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // Real Storefront with 3D Rising Bar Chart Illustration
                const OnboardingIllustration(
                  type: IllustrationType.introductionHub,
                  height: 240,
                ),

                const Spacer(flex: 2),

                // Title
                Text(
                  'Sell More,\nGrow Faster',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E242B),
                    letterSpacing: -0.5,
                    height: 1.25,
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle
                Text(
                  'Reach more customers\nwith Passwala',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: VendorColors.secondaryText,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 22),

                // 3-Dot Pagination (Middle dot active)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDot(isActive: false),
                    const SizedBox(width: 6),
                    _buildDot(isActive: true),
                    const SizedBox(width: 6),
                    _buildDot(isActive: false),
                  ],
                ),

                const Spacer(flex: 3),

                // Primary Action: Next
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const VendorBenefitsScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: VendorColors.primaryOrange,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: Text(
                      'Next',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Secondary Action: Skip
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const VendorGetStartedScreen(),
                      ),
                    );
                  },
                  child: Text(
                    'Skip',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDot({required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 7,
      width: isActive ? 22 : 7,
      decoration: BoxDecoration(
        color: isActive ? VendorColors.primaryOrange : const Color(0xFFFFD4B2),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
