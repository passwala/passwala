import 'package:flutter/material.dart';
import '../theme/vendor_colors.dart';

enum IllustrationType {
  welcomeBusinessOwner,
  introductionHub,
  benefitsGrowth,
  getStartedChoice,
}

/// Rich illustration component that renders the authentic vendor onboarding artwork.
class OnboardingIllustration extends StatelessWidget {
  final IllustrationType type;
  final double height;

  const OnboardingIllustration({
    super.key,
    required this.type,
    this.height = 240,
  });

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case IllustrationType.welcomeBusinessOwner:
        return _buildArtCard(
          assetPath: 'assets/images/vendor_welcome_illustration.jpg',
          fallbackIcon: Icons.store_rounded,
        );
      case IllustrationType.introductionHub:
        return _buildArtCard(
          assetPath: 'assets/images/vendor_growth_illustration.jpg',
          fallbackIcon: Icons.trending_up_rounded,
        );
      case IllustrationType.benefitsGrowth:
        return _buildBenefitsArt();
      case IllustrationType.getStartedChoice:
        return _buildGetStartedArt();
    }
  }

  Widget _buildArtCard({
    required String assetPath,
    required IconData fallbackIcon,
  }) {
    return Center(
      child: Container(
        height: height,
        width: height * 1.25,
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: VendorColors.primaryOrange.withValues(alpha: 0.10),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Image.asset(
            assetPath,
            height: height,
            width: height * 1.25,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFFFFF2E6),
                child: Center(
                  child: Icon(
                    fallbackIcon,
                    size: height * 0.4,
                    color: VendorColors.primaryOrange,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitsArt() {
    return Center(
      child: Container(
        height: height,
        width: height * 1.2,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6EE),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Icon(
            Icons.auto_graph_rounded,
            size: height * 0.45,
            color: VendorColors.primaryOrange,
          ),
        ),
      ),
    );
  }

  Widget _buildGetStartedArt() {
    return Center(
      child: Container(
        height: height,
        width: height * 1.2,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6EE),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Icon(
            Icons.storefront_rounded,
            size: height * 0.45,
            color: VendorColors.primaryOrange,
          ),
        ),
      ),
    );
  }
}
