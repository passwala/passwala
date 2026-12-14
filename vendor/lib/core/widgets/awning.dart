import 'package:flutter/material.dart';

import '../theme/vendor_colors.dart';

/// Clips a box so its bottom edge is a row of scallops, like a shop awning.
class ScallopClipper extends CustomClipper<Path> {
  /// Width of one scallop.
  final double scallop;

  /// How deep each scallop hangs below the straight part.
  final double depth;

  const ScallopClipper({this.scallop = 44, this.depth = 14});

  @override
  Path getClip(Size size) {
    final count = (size.width / scallop).ceil().clamp(1, 200);
    final w = size.width / count;
    final base = size.height - depth;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, base);
    for (var i = count - 1; i >= 0; i--) {
      final left = i * w;
      path.arcToPoint(
        Offset(left, base),
        radius: Radius.elliptical(w / 2, depth),
        clockwise: true,
      );
    }
    return path..close();
  }

  @override
  bool shouldReclip(ScallopClipper old) =>
      old.scallop != scallop || old.depth != depth;
}

/// A striped shop awning: alternating stripes with a scalloped edge.
/// Used as the signature strip at the top of Passwala Business screens.
class AwningStrip extends StatelessWidget {
  final double height;
  final Color stripe;
  final Color gap;
  final double scallop;

  const AwningStrip({
    super.key,
    this.height = 34,
    this.stripe = VendorColors.primaryOrange,
    this.gap = Colors.white,
    this.scallop = 44,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipPath(
        clipper: ScallopClipper(scallop: scallop, depth: height * 0.36),
        child: CustomPaint(painter: _StripePainter(stripe, gap, scallop / 2)),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  final Color stripe;
  final Color gap;
  final double width;

  const _StripePainter(this.stripe, this.gap, this.width);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = gap);
    final count = (size.width / (width * 2)).ceil().clamp(1, 200);
    final w = size.width / (count * 2);
    final paint = Paint()..color = stripe;
    for (var i = 0; i < count * 2; i += 2) {
      canvas.drawRect(Rect.fromLTWH(i * w, 0, w, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) =>
      old.stripe != stripe || old.gap != gap || old.width != width;
}
