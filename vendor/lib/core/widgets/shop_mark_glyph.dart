import 'package:flutter/material.dart';

/// The Passwala Business glyph: a striped shop awning with a "P" under it,
/// like a shop front. Drawn in one colour so it works on any background.
class ShopMarkGlyph extends StatelessWidget {
  final double size;
  final Color color;

  const ShopMarkGlyph({
    super.key,
    required this.size,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: ShopMarkPainter(color)),
    );
  }
}

class ShopMarkPainter extends CustomPainter {
  final Color color;

  const ShopMarkPainter(this.color);

  /// The glyph in a 1 x 1 box.
  static Path unitPath() {
    // Roof: a solid bar across the top.
    var shape = Path()
      ..addRRect(
        RRect.fromLTRBR(0.02, 0.02, 0.98, 0.11, const Radius.circular(0.045)),
      );

    // Awning under the roof: a band with a scalloped edge and stripes.
    const top = 0.145, band = 0.22, r = 0.11;
    var awning = Path()..addRect(const Rect.fromLTRB(0.06, top, 0.94, band));
    for (final cx in const [0.17, 0.39, 0.61, 0.83]) {
      awning = Path.combine(
        PathOperation.union,
        awning,
        Path()..addOval(Rect.fromCircle(center: Offset(cx, band), radius: r)),
      );
    }
    // Keep only the lower half of each scallop.
    awning = Path.combine(
      PathOperation.intersect,
      awning,
      Path()..addRect(const Rect.fromLTRB(0, top, 1, band + r)),
    );
    for (final x in const [0.28, 0.50, 0.72]) {
      awning = Path.combine(
        PathOperation.difference,
        awning,
        Path()
          ..addRect(Rect.fromLTRB(x - 0.014, top - 0.01, x + 0.014, band + r)),
      );
    }
    shape = Path.combine(PathOperation.union, shape, awning);

    // The "P": a stem and a round bowl with a window-like counter.
    final p = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(0.22, 0.44, 0.43, 0.98, const Radius.circular(0.06)),
      ),
      Path()..addRRect(
        RRect.fromLTRBAndCorners(
          0.22,
          0.44,
          0.81,
          0.81,
          topLeft: const Radius.circular(0.06),
          bottomLeft: const Radius.circular(0.06),
          topRight: const Radius.circular(0.185),
          bottomRight: const Radius.circular(0.185),
        ),
      ),
    );
    final glyph = Path.combine(
      PathOperation.difference,
      p,
      Path()..addRRect(
        RRect.fromLTRBR(0.43, 0.56, 0.63, 0.69, const Radius.circular(0.065)),
      ),
    );
    return Path.combine(PathOperation.union, shape, glyph);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = Matrix4.diagonal3Values(size.width, size.height, 1);
    canvas.drawPath(
      unitPath().transform(m.storage),
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(ShopMarkPainter old) => old.color != color;
}
