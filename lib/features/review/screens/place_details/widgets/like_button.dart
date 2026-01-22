import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../controllers/place_controller.dart';
import '../../../controllers/place_like_controller.dart';

class PlaceLikeButton extends StatelessWidget {
  final String placeId;

  const PlaceLikeButton({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    // Inject and initialize the specific controller for this placeId
    final controller = Get.put(
      PlaceLikeController(placeId: placeId),
      tag: placeId,
    );

    final PlaceController sharedController = PlaceController.instance;

    return Obx(() {
      final bool isToggling = controller.isToggling.value;
      final bool isLiked = controller.isLiked.value;

      return InkWell(
        onTap: isToggling ? null : controller.toggleLike,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isLiked
                ? AppColors.favoriteColor.withValues(alpha: 0.1)
                : AppColors.darkGrey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isToggling)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  isLiked ? Iconsax.heart5 : Iconsax.heart,
                  color: isLiked ? AppColors.favoriteColor : AppColors.darkGrey,
                  size: AppSizes.iconMd,
                ),
              const SizedBox(width: 8),
              Text(
                sharedController.formatCount(controller.likeCount.value),
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  color: isLiked ? AppColors.favoriteColor : AppColors.darkGrey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
