import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Stacked "tile" icon: a tilted peach card behind a glossy orange squircle.
class PasswalaServiceIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const PasswalaServiceIcon({super.key, required this.icon, this.size = 54});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.32);

    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -12 * math.pi / 180,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: const Color(0xFFFFD8BF),
                borderRadius: radius,
              ),
            ),
          ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFF9A3C), AppColors.primaryGradientEnd],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.30),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  top: size * 0.12,
                  right: size * 0.14,
                  child: Container(
                    width: size * 0.12,
                    height: size * 0.12,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Center(
                  child: Icon(icon, color: Colors.white, size: size * 0.48),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
