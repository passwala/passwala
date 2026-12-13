import 'package:flutter/material.dart';

import '../theme/vendor_colors.dart';

/// Icon illustration for empty screens: a soft orange blob with a big
/// gradient icon in the middle and small icons floating around it.
class EmptyIllustration extends StatelessWidget {
  final IconData icon;
  final List<IconData> accents;
  final double size;

  const EmptyIllustration({
    super.key,
    required this.icon,
    this.accents = const [],
    this.size = 150,
  });

  static const _spots = [
    Alignment(-0.95, -0.55),
    Alignment(0.95, -0.75),
    Alignment(0.9, 0.75),
    Alignment(-0.85, 0.85),
  ];

  @override
  Widget build(BuildContext context) {
    final core = size * 0.46;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.86,
            height: size * 0.86,
            decoration: const BoxDecoration(
              color: VendorColors.surfaceSubtle,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: size * 0.64,
            height: size * 0.64,
            decoration: const BoxDecoration(
              color: VendorColors.lightOrange,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: core,
            height: core,
            decoration: BoxDecoration(
              gradient: VendorColors.primaryGradient,
              borderRadius: BorderRadius.circular(core * 0.32),
              boxShadow: [
                BoxShadow(
                  color: VendorColors.primaryOrange.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: core * 0.52),
          ),
          for (var i = 0; i < accents.length && i < _spots.length; i++)
            Align(
              alignment: _spots[i],
              child: Container(
                width: size * 0.22,
                height: size * 0.22,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: VendorColors.lightOrange,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  accents[i],
                  size: size * 0.11,
                  color: VendorColors.primaryOrange,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
