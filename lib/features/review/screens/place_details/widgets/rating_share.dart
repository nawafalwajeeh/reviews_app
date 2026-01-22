import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../common/widgets/icons/circular_icon.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../models/place_model.dart';

class RatingAndShareWidget extends StatelessWidget {
  const RatingAndShareWidget({super.key, required this.place});
  final PlaceModel place;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Rating Display
        Row(
          children: [
            const Icon(Iconsax.star5, color: Colors.amber, size: 24),
            const SizedBox(width: AppSizes.xs),
            Text(
              place.averageRating.toString(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(width: AppSizes.sm),
            Text(
              '(${place.reviewsCount} ${AppLocalizations.of(context).reviews})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),

        // Share Button - REAL FUNCTIONALITY
        // Share Button - REAL FUNCTIONALITY
        Row(
          children: [
            Column(
              children: [
                AppCircularIcon(
                  icon: Iconsax.share,
                  color: AppColors.dark,
                  backgroundColor: Colors.grey.shade100,
                  onPressed: () => _sharePlace(context),
                ),

                if (place.shareCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Text(
                      place.shareCount.toString(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  /// Share place with deep link
  //   Future<void> _sharePlace(BuildContext context) async {
  //     try {
  //       // Create deep link (you can customize this with your actual deep link scheme)
  //       final deepLink = 'reviewsapp://place/${place.id}';

  //       // Create shareable message
  //       final message =
  //           '''
  // 🌟 ${place.title}

  // ${place.description.isNotEmpty ? '${place.description}\n\n' : ''}⭐ Rating: ${place.averageRating.toStringAsFixed(1)}/5.0
  // 📍 ${place.address.toString()}
  // ${place.phoneNumber?.isNotEmpty == true ? '📞 ${place.phoneNumber}\n' : ''}
  // 👀 ${place.viewCount} views • ❤️ ${place.likeCount} likes

  // Check it out in Reviews App!
  // $deepLink
  // ''';

  //       await Share.share(message, subject: '${place.title} - Reviews App');
  //     } catch (e) {
  //       debugPrint('Error sharing place: $e');
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Failed to share: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }

  Future<void> _sharePlace(BuildContext context) async {
    try {
      // Create deep links
      final customDeepLink = 'reviewsapp://place/${place.id}';
      final webDeepLink =
          'https://places-edd54.firebaseapp.com/place/${place.id}';

      // Create shareable message
      //       final message =
      //           '''
      // 🌟 ${place.title}

      // ${place.description.isNotEmpty ? '${place.description}\n\n' : ''}
      // ⭐ Rating: ${place.averageRating.toStringAsFixed(1)}/5.0
      // 📍 ${place.address.toString()}
      // ${place.phoneNumber?.isNotEmpty == true ? '📞 ${place.phoneNumber}\n' : ''}

      // 👀 ${place.viewCount} views • ❤️ ${place.likeCount} likes

      // 📱 Open in Places App:
      // $customDeepLink

      // 🌐 Or view online:
      // $webDeepLink
      // ''';

      /// Localized
      final message =
          '''
        🌟 ${place.title}

        ${place.description.isNotEmpty ? '${place.description}\n\n' : ''}
        ⭐ ${txt.rating}: ${place.averageRating.toStringAsFixed(1)}/5.0
        📍 ${place.address.toString()}
        ${place.phoneNumber?.isNotEmpty == true ? '📞 ${place.phoneNumber}\n' : ''}

        👀 ${place.viewCount} ${txt.views} • ❤️ ${place.likeCount} ${txt.likes}

        📱 ${txt.openInPlacesApp}:
        $customDeepLink

        🌐 ${txt.orViewOnline}:
        $webDeepLink
        ''';

      await SharePlus.instance.share(
        ShareParams(
          text: message,
          subject: '${place.title} - Places App',
          sharePositionOrigin: Rect.fromLTWH(0, 0, 100, 100),
        ),
      );

      // Record Share
      PlaceController.instance.recordPlaceShare(place.id);
    } catch (e) {
      debugPrint('Error sharing place: $e');
      if (context.mounted) {
        // Show error to user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
