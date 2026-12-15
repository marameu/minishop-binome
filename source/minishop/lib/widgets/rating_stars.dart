import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double? rating;
  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    final value = rating;
    if (value == null) {
      return const Text(
        'Pas encore noté',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12),
      );
    }

    // floor() counts only whole stars: 3.9 gives three full stars.
    final fullStars = value.clamp(0, 5).floor();
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            Icon(
              i < fullStars ? Icons.star : Icons.star_border,
              size: 16,
              color: Colors.amber[700],
            ),
          const SizedBox(width: 4),
          Text(value.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
