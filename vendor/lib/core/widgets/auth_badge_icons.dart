import 'package:flutter/material.dart';

/// Screen 07: Security shield with lock and verified green checkmark badge.
class AuthShieldBadge extends StatelessWidget {
  final double size;

  const AuthShieldBadge({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Shield Base
          CustomPaint(
            size: Size(size * 0.88, size * 0.95),
            painter: _ShieldPainter(),
          ),

          // Central Orange Lock Icon
          Center(
            child: Icon(
              Icons.lock_rounded,
              size: size * 0.42,
              color: const Color(0xFFFF6B00),
            ),
          ),

          // Overlapping Green Checkmark Badge (Bottom Right)
          Positioned(
            right: 0,
            bottom: 2,
            child: Container(
              width: size * 0.32,
              height: size * 0.32,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.check_rounded,
                size: size * 0.20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w * 0.5, 0);
    path.cubicTo(w * 0.85, 0, w, h * 0.15, w, h * 0.45);
    path.cubicTo(w, h * 0.75, w * 0.65, h * 0.95, w * 0.5, h);
    path.cubicTo(w * 0.35, h * 0.95, 0, h * 0.75, 0, h * 0.45);
    path.cubicTo(0, h * 0.15, w * 0.15, 0, w * 0.5, 0);
    path.close();

    // Fill with soft peach/orange
    final fillPaint = Paint()
      ..color = const Color(0xFFFFF2E6)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Stroke with subtle orange border
    final borderPaint = Paint()
      ..color = const Color(0xFFFFB074).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Screen 09: Glowing circular lock emblem.
class AuthLockBadge extends StatelessWidget {
  final double size;

  const AuthLockBadge({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF2E6),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFFFB074).withValues(alpha: 0.6),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B00).withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.lock_rounded,
          size: size * 0.46,
          color: const Color(0xFFFF6B00),
        ),
      ),
    );
  }
}

/// Screen 10: Document sheet emblem with green verified checkmark.
class AuthDocumentBadge extends StatelessWidget {
  final double size;

  const AuthDocumentBadge({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Document Sheet Container
          Container(
            width: size * 0.85,
            height: size * 0.90,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2E6),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFFFB074).withValues(alpha: 0.6),
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B00).withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.description_rounded,
                size: size * 0.44,
                color: const Color(0xFFFF6B00),
              ),
            ),
          ),

          // Overlapping Green Checkmark Badge (Bottom Right)
          Positioned(
            right: 0,
            bottom: 2,
            child: Container(
              width: size * 0.32,
              height: size * 0.32,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.check_rounded,
                size: size * 0.20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
