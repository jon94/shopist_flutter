import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final int numRatings;

  const StarRating({super.key, required this.rating, required this.numRatings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stars = <Widget>[];
    final roundedRating = rating.round();
    for (int i = 0; i < 5; ++i) {
      final IconData star;
      if (i < roundedRating) {
        star = Icons.star;
      } else if (i == roundedRating && rating.remainder(1) > 0) {
        star = Icons.star_half;
      } else {
        star = Icons.star_border;
      }
      stars.add(Icon(
        star,
        size: 18,
      ));
    }
    return Row(
      children: [
        ...stars,
        Text(
          '($numRatings)',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
