import 'package:flutter/material.dart';

import 'passwala_mark.dart';

/// Brand logo block: the Passwala mark with the "Passwala BUSINESS" word
/// under it. [size] is the overall height.
class PasswalaVendorBrandLogo extends StatelessWidget {
  final double size;
  final bool showShadow;
  final bool onOrange;

  const PasswalaVendorBrandLogo({
    super.key,
    this.size = 140,
    this.showShadow = false,
    this.onOrange = false,
  });

  @override
  Widget build(BuildContext context) {
    final mark = size * 0.56;
    return SizedBox(
      height: size,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PasswalaMark(size: mark, shadow: true, inverted: onOrange),
            SizedBox(height: size * 0.08),
            PasswalaWordmark(fontSize: size * 0.17, onOrange: onOrange),
          ],
        ),
      ),
    );
  }
}
