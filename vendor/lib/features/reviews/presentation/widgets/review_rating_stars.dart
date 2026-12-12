import 'package:flutter/material.dart';

class ReviewRatingStars extends StatelessWidget {
  final int rating;
  final double size;
  final Color activeColor;
  final Color inactiveColor;

  const ReviewRatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.activeColor = const Color(0xFFF59E0B),
    this.inactiveColor = const Color(0xFFE5E7EB),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final isFilled = index < rating;
        return Padding(
          padding: const EdgeInsets.only(right: 2),
          child: Icon(
            isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: isFilled ? activeColor : inactiveColor,
          ),
        );
      }),
    );
  }
}
