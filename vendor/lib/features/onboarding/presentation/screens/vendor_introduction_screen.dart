import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/onboarding_page.dart';
import 'vendor_benefits_screen.dart';
import 'vendor_get_started_screen.dart';

/// SCREEN 03 – VENDOR INTRODUCTION SCREEN
/// Growth illustration with three quick points.
class VendorIntroductionScreen extends StatelessWidget {
  const VendorIntroductionScreen({super.key});

  void _go(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      step: 0,
      onNext: () => _go(context, const VendorBenefitsScreen()),
      onSkip: () => _go(context, const VendorGetStartedScreen()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4EA),
                borderRadius: BorderRadius.circular(28),
              ),
              padding: const EdgeInsets.all(14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/vendor_growth_illustration.jpg',
                  fit: BoxFit.cover,
                  cacheWidth: 900,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.trending_up_rounded,
                    size: 80,
                    color: VendorColors.primaryOrange,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const OnboardingTitle(lead: 'Sell more,\n', accent: 'grow faster'),
          const SizedBox(height: 14),
          const _Point(
            icon: Icons.near_me_rounded,
            text: 'Customers nearby find your shop on the map',
          ),
          const _Point(
            icon: Icons.notifications_active_rounded,
            text: 'Get an alert for every new order or booking',
          ),
          const _Point(
            icon: Icons.bar_chart_rounded,
            text: 'See daily sales at a glance',
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Point({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: VendorColors.lightOrange,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: VendorColors.primaryOrange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: VendorColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
