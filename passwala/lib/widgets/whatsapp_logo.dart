import 'package:flutter/material.dart';

/// Official WhatsApp Logo Asset Widget
class WhatsAppLogo extends StatelessWidget {
  final double size;

  const WhatsAppLogo({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/whatsapp_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
