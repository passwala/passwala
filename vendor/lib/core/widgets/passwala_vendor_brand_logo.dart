import 'package:flutter/material.dart';

/// Renders the real official Passwala Vendor brand logo cleanly and crisply.
class PasswalaVendorBrandLogo extends StatelessWidget {
  final double size;
  final bool showShadow;

  const PasswalaVendorBrandLogo({
    super.key,
    this.size = 140,
    this.showShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    if (showShadow) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B00).withValues(alpha: 0.15),
              blurRadius: size * 0.20,
              offset: Offset(0, size * 0.06),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.22),
          child: Image.asset(
            'assets/icon/passwala_vendor_icon.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/icon/passwala_vendor_icon.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              Icons.storefront_rounded,
              size: size * 0.5,
              color: const Color(0xFFFF6B00),
            ),
          );
        },
      ),
    );
  }
}
