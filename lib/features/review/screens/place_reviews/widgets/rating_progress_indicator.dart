import 'package:flutter/material.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'progress_indicator_and_rating.dart';

class OverallPlaceRating extends StatelessWidget {
  final String rating;
  final int totalReviews;
  final Map<String, int> ratingDistribution;

  const OverallPlaceRating({
    super.key,
    required this.rating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rating, style: Theme.of(context).textTheme.displayLarge),
              Text(
                '$totalReviews ${totalReviews == 1 ? (txt.review.isEmpty ? txt.reviews : txt.review) : txt.reviews}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),

        Expanded(
          flex: 7,
          child: Column(
            children: [
              _buildRatingProgressIndicator(5),
              _buildRatingProgressIndicator(4),
              _buildRatingProgressIndicator(3),
              _buildRatingProgressIndicator(2),
              _buildRatingProgressIndicator(1),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatingProgressIndicator(int starRating) {
    final count = ratingDistribution[starRating.toString()] ?? 0;
    final percentage = totalReviews > 0 ? count / totalReviews : 0.0;

    return AppRatingProgressIndicator(
      text: starRating.toString(),
      value: percentage,
    );
  }
}

// import 'package:flutter/material.dart';

// import 'progress_indicator_and_rating.dart';

// class OverallPlaceRating extends StatelessWidget {
//   const OverallPlaceRating({super.key, this.rating = '4.8'});

//   final String rating;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           flex: 3,
//           child: Text(rating, style: Theme.of(context).textTheme.displayLarge),
//         ),

//         Expanded(
//           flex: 7,
//           child: Column(
//             children: [
//               AppRatingProgressIndicator(text: '5', value: 1.0),
//               AppRatingProgressIndicator(text: '4', value: 0.8),
//               AppRatingProgressIndicator(text: '3', value: 0.6),
//               AppRatingProgressIndicator(text: '2', value: 0.4),
//               AppRatingProgressIndicator(text: '1', value: 0.2),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

