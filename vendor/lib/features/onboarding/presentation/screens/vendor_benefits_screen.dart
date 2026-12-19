import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/onboarding_page.dart';
import 'vendor_get_started_screen.dart';

/// SCREEN 04 – VENDOR BENEFITS SCREEN
/// Four reasons to sell on Passwala, each with its own colour.
class VendorBenefitsScreen extends StatelessWidget {
  const VendorBenefitsScreen({super.key});

  static const _items = [
    _Benefit(
      icon: Icons.trending_up_rounded,
      title: 'More sales',
      text: 'New customers from your area every day',
      color: Color(0xFFFF6B00),
      tint: Color(0xFFFFF1E6),
    ),
    _Benefit(
      icon: Icons.groups_rounded,
      title: 'Loyal buyers',
      text: 'Reviews and offers bring them back',
      color: Color(0xFF2563EB),
      tint: Color(0xFFEAF1FF),
    ),
    _Benefit(
      icon: Icons.bolt_rounded,
      title: 'Easy to run',
      text: 'Products, orders and payments in one place',
      color: Color(0xFF0E9F6E),
      tint: Color(0xFFE7F8F1),
    ),
    _Benefit(
      icon: Icons.support_agent_rounded,
      title: 'Real support',
      text: 'Talk to our team when you need help',
      color: Color(0xFFDB2777),
      tint: Color(0xFFFDECF4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    void go() => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const VendorGetStartedScreen()));
    return OnboardingPage(
      step: 1,
      onNext: go,
      onSkip: go,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          const OnboardingTitle(lead: 'Why sell on\n', accent: 'Passwala?'),
          const SizedBox(height: 8),
          Text(
            'Everything a local business needs to sell online.',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: VendorColors.secondaryText,
            ),
          ),
          const SizedBox(height: 22),
          for (var r = 0; r < 2; r++) ...[
            // Taller when the font is bigger, so the text always fits.
            SizedBox(
              height:
                  168 *
                      MediaQuery.textScalerOf(
                        context,
                      ).scale(1).clamp(1.0, 1.25) +
                  8,
              child: Row(
                children: [
                  Expanded(child: _BenefitTile(item: _items[r * 2])),
                  const SizedBox(width: 12),
                  Expanded(child: _BenefitTile(item: _items[r * 2 + 1])),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}

class _Benefit {
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  final Color tint;

  const _Benefit({
    required this.icon,
    required this.title,
    required this.text,
    required this.color,
    required this.tint,
  });
}

class _BenefitTile extends StatelessWidget {
  final _Benefit item;

  const _BenefitTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: item.tint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: Colors.white, size: 24),
          ),
          const Spacer(),
          Text(
            item.title,
            style: GoogleFonts.poppins(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              height: 1.35,
              color: VendorColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
