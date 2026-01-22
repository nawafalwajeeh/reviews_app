// lib/common/widgets/place/like_button/place_like_button.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../../features/review/controllers/place_controller.dart';
import '../../../../features/review/controllers/place_like_controller.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';

class CustomPlaceLikeButton extends StatelessWidget {
  final String placeId;
  final double iconSize;
  final bool showCounter;

  const CustomPlaceLikeButton({
    super.key,
    required this.placeId,
    this.iconSize = AppSizes.iconLg,
    this.showCounter = true,
  });

  @override
  Widget build(BuildContext context) {
    // Inject and initialize the specific controller for this placeId
    final controller = Get.put(
      PlaceLikeController(placeId: placeId),
      tag: placeId,
    );

    final sharedController = PlaceController.instance;

    return Obx(() {
      final bool isToggling = controller.isToggling.value;
      final bool isLiked = controller.isLiked.value;

      final double scaleFactor = iconSize / AppSizes.iconLg;

      return InkWell(
        onTap: isToggling
            ? null
            : () {
                if (AuthenticationRepository.instance.isGuestUser) {
                  AppGuestInterceptor.showSignInPrompt();
                } else {
                  AppHelperFunctions.triggerHapticFeedback();
                  controller.toggleLike();
                }
              },
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10 * scaleFactor,
            vertical: 6 * scaleFactor,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isToggling)
                SizedBox(
                  width: 14 * scaleFactor,
                  height: 14 * scaleFactor,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                Icon(
                  isLiked ? Iconsax.heart5 : Iconsax.heart,
                  color: isLiked ? AppColors.favoriteColor : Colors.white,
                  size: iconSize,
                ),
              if (showCounter) ...[
                SizedBox(width: 8 * scaleFactor),
                Text(
                  sharedController.formatCount(controller.likeCount.value),
                  style: TextStyle(
                    fontSize: 14 * scaleFactor,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
