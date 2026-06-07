// lib/widgets/rating_stars.dart

import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          Icons.star,
          size: size,
          color: i < rating.round() ? const Color(0xFFf59e0b) : const Color(0xFFD1CDC7),
        );
      }),
    );
  }
}
