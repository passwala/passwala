import 'package:flutter/material.dart';

/// The Passwala "P" with the location pin: the same mark as the customer
/// app, tinted to [color] so it sits on orange or white.
class ShopMarkGlyph extends StatelessWidget {
  final double size;
  final Color color;

  const ShopMarkGlyph({super.key, this.size = 48, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/passwala_p_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    );
  }
}
