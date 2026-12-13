import 'package:flutter/material.dart';
import '../theme/vendor_colors.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final bool showAmbientGlow;
  final Color? color;

  const AppBackground({
    super.key,
    required this.child,
    this.showAmbientGlow = true,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color ?? VendorColors.background,
      child: Stack(
        children: [
          if (showAmbientGlow) ...[
            // Soft top-right ambient orange glow
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      VendorColors.primaryOrange.withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Soft bottom-left ambient glow
            Positioned(
              bottom: -60,
              left: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      VendorColors.secondaryOrange.withValues(alpha: 0.06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
          SafeArea(child: child),
        ],
      ),
    );
  }
}
