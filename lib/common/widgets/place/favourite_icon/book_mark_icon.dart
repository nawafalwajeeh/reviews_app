// lib/common/widgets/place/bookmark_icon/bookmark_icon.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';

import '../../../../features/review/controllers/favourite_controller.dart';

class AppBookmarkIcon extends StatelessWidget {
  const AppBookmarkIcon({
    super.key,
    required this.placeId,
    this.iconSize = 20,
    this.containerSize = 40,
  });

  final String placeId;
  final double iconSize;
  final double containerSize;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FavouritesController());

    return Obx(
      () => GestureDetector(
        onTap: () => controller.toggleFavoritePlaces(placeId),
        child: Container(
          width: containerSize,
          height: containerSize,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              controller.isFavorite(placeId)
                  ? Iconsax.bookmark_25
                  : Iconsax.bookmark_2,
              color: controller.isFavorite(placeId)
                  ? AppColors.favoriteColor
                  : Colors.white,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }
}
