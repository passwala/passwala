import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/responsive_layout.dart';
import 'vendor_get_started_screen.dart';

/// SCREEN 04 – VENDOR BENEFITS SCREEN
/// Clean vertical showcase of the 4 key advantages for Passwala merchant partners.
class VendorBenefitsScreen extends StatelessWidget {
  const VendorBenefitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AppBackground(
        showAmbientGlow: true,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // 4 Clean Benefit Rows matching design sheet
                _buildBenefitItem(
                  icon: Icons.trending_up_rounded,
                  line1: 'Increase Sales',
                  line2: '& Revenue',
                ),
                const SizedBox(height: 28),

                _buildBenefitItem(
                  icon: Icons.groups_rounded,
                  line1: 'Get More',
                  line2: 'Customers',
                ),
                const SizedBox(height: 28),

                _buildBenefitItem(
                  icon: Icons.star_rounded,
                  line1: 'Manage Business',
                  line2: 'Easily',
                ),
                const SizedBox(height: 28),

                _buildBenefitItem(
                  icon: Icons.support_agent_rounded,
                  line1: 'Dedicated',
                  line2: 'Support',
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
                          builder: (context) => const VendorGetStartedScreen(),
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

  Widget _buildBenefitItem({
    required IconData icon,
    required String line1,
    required String line2,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2E6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 32,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                line1,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E242B),
                  height: 1.25,
                ),
              ),
              Text(
                line2,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E242B),
                  height: 1.25,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
