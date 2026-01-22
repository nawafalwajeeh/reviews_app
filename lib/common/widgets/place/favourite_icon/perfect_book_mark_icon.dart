// Perfect circular bookmark with centered icon
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../features/review/controllers/favourite_controller.dart';
import '../../../../utils/constants/colors.dart';

class PerfectBookmarkIcon extends StatelessWidget {
  final String placeId;
  final double size;

  const PerfectBookmarkIcon({super.key, required this.placeId, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FavouritesController());

    return Obx(
      () => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.toggleFavoritePlaces(placeId),
          borderRadius: BorderRadius.circular(size / 2),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              controller.isFavorite(placeId)
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: controller.isFavorite(placeId)
                  ? AppColors.favoriteColor
                  : Colors.white,
              size: size * 0.5, // 50% of container size
            ),
          ),
        ),
      ),
    );
  }
}
