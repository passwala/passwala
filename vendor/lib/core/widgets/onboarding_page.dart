import 'package:flutter/material.dart' hide Text;
import '../i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/vendor_colors.dart';
import 'responsive_layout.dart';

/// Shared layout for the onboarding pages: step bar and Skip on top, the
/// page body, then a big Next button.
class OnboardingPage extends StatelessWidget {
  final int step;
  final int steps;
  final Widget child;
  final String nextLabel;
  final VoidCallback onNext;
  final VoidCallback? onSkip;

  const OnboardingPage({
    super.key,
    required this.step,
    this.steps = 3,
    required this.child,
    this.nextLabel = 'Next',
    required this.onNext,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: ResponsiveLayout(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < steps; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 6),
                      height: 6,
                      width: i == step ? 26 : 10,
                      decoration: BoxDecoration(
                        color: i <= step
                            ? VendorColors.primaryOrange
                            : VendorColors.lightOrange,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  const Spacer(),
                  if (onSkip != null)
                    TextButton(
                      onPressed: onSkip,
                      child: Text(
                        'Skip',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: VendorColors.secondaryText,
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(child: child),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: onNext,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        nextLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Big two-tone heading: [lead] in dark, [accent] in orange.
class OnboardingTitle extends StatelessWidget {
  final String lead;
  final String accent;
  final TextAlign align;

  const OnboardingTitle({
    super.key,
    required this.lead,
    required this.accent,
    this.align = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: lead,
        children: [
          TextSpan(
            text: accent,
            style: GoogleFonts.poppins(color: VendorColors.primaryOrange),
          ),
        ],
      ),
      textAlign: align,
      style: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.18,
        letterSpacing: -0.5,
        color: VendorColors.primaryText,
      ),
    );
  }
}
