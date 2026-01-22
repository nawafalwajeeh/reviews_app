import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/images/place_image_slider.dart';
import 'package:reviews_app/common/widgets/place/favourite_icon/perfect_book_mark_icon.dart';
import 'package:reviews_app/common/widgets/place/favourite_icon/place_like_button.dart';
import 'package:reviews_app/common/widgets/texts/category_name_text.dart';
import 'package:reviews_app/common/widgets/texts/place_title_text.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../controllers/place_map_controller.dart';
import '../../creator/creator_details.dart';
import '../../place_details/place_details.dart';
import 'package:reviews_app/common/widgets/animations/fade_in_slide.dart';

class PlaceBottomSheet extends StatelessWidget {
  final PlaceModel place;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const PlaceBottomSheet({
    super.key,
    required this.place,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final controller = PlacesMapController.instance;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: FadeInSlide(
        duration: const Duration(milliseconds: 600),
        direction: FadeInSlideDirection.bottomToTop,
        child: Container(
          margin: const EdgeInsets.all(AppSizes.defaultSpace),
          decoration: BoxDecoration(
            color: dark ? AppColors.darkerGrey : AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: AppSizes.sm),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppSizes.defaultSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with close button
                    Row(
                      children: [
                        Expanded(
                          child: PlaceTitleText(
                            title: place.title,
                            location: place.address.shortAddress,
                            isVerified: true,
                            titleColor: dark
                                ? AppColors.white
                                : AppColors.black,
                            placeTitleSize: TextSizes.medium,
                          ),
                        ),
                        // Like and Bookmark icons row
                        PerfectBookmarkIcon(placeId: place.id, size: 35),
                        CustomPlaceLikeButton(
                          placeId: place.id,
                          iconSize: AppSizes.iconMd,
                        ),
                        IconButton(
                          icon: const Icon(Iconsax.close_circle),
                          onPressed: onClose,
                          color: dark ? AppColors.light : AppColors.darkerGrey,
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSizes.md),
                    // Place thumbnail and details
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail
                        // ClipRRect(
                        //   borderRadius: BorderRadius.circular(AppSizes.sm),
                        //   child: CachedNetworkImage(
                        //     imageUrl: place.thumbnail,
                        //     width: 80,
                        //     height: 80,
                        //     fit: BoxFit.cover,
                        //     errorWidget: (context, url, error) => Container(
                        //       width: 80,
                        //       height: 80,
                        //       color: AppColors.grey,
                        //       child: const Icon(Iconsax.gallery),
                        //     ),
                        //   ),
                        // ),
                        PlaceImageSlider(
                          thumbnail: place.thumbnail,
                          images: place.images,
                          // videos: place.videos,
                          // width: double.infinity,
                          width: 80,
                          // height: 200,
                          height: 80,
                          borderRadius: BorderRadius.circular(
                            AppSizes.cardRadiusLg,
                          ),
                          darkMode: dark,
                          // showIndicators: (place.images?.length ?? 0) > 0,
                          showIndicators: false,
                          autoPlay: true,
                          autoPlayInterval: const Duration(seconds: 5),
                          gradientStart: Alignment.topCenter,
                          gradientEnd: Alignment.bottomCenter,
                        ),

                        const SizedBox(width: AppSizes.md),

                        // Place details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Rating and reviews
                              Row(
                                children: [
                                  Icon(
                                    Iconsax.star1,
                                    size: 16,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: AppSizes.xs),
                                  Text(
                                    place.averageRating.toStringAsFixed(1),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(width: AppSizes.sm),
                                  Text(
                                    // '(${place.reviewsCount} reviews)',
                                    '(${place.reviewsCount} ${AppLocalizations.of(context).reviews})',

                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: AppColors.darkGrey),
                                  ),
                                ],
                              ),

                              const SizedBox(height: AppSizes.xs),

                              CategoryNameText(
                                categoryId: place.categoryId,
                                textColor: dark
                                    ? AppColors.white
                                    : AppColors.primaryColor,
                              ),

                              const SizedBox(height: AppSizes.xs),

                              // Distance from user (Premium Feature)
                              Obx(
                                () =>
                                    controller.distanceToSelectedPlace.value > 0
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSizes.sm,
                                          vertical: AppSizes.xs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.cardRadiusSm,
                                          ),
                                          border: Border.all(
                                            color: AppColors.primaryColor
                                                .withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Iconsax.routing_2,
                                              size: 14,
                                              color: AppColors.primaryColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              controller
                                                          .distanceToSelectedPlace
                                                          .value <
                                                      1000
                                                  ? '${controller.distanceToSelectedPlace.value.toStringAsFixed(0)} ${AppLocalizations.of(context).mAway}'
                                                  : '${(controller.distanceToSelectedPlace.value / 1000).toStringAsFixed(1)} ${AppLocalizations.of(context).kmAway}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    // color: AppColors.primaryColor,
                                                    color: dark
                                                        ? AppColors.white
                                                        : AppColors
                                                              .primaryColor,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 11,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : const SizedBox(),
                              ),

                              const SizedBox(height: AppSizes.sm),

                              // Description preview
                              if (place.description.isNotEmpty)
                                Text(
                                  place.description.length > 100
                                      ? '${place.description.substring(0, 100)}...'
                                      : place.description,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: dark
                                            ? AppColors.lightGrey
                                            : AppColors.darkGrey,
                                      ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),

                              // const SizedBox(height: AppSizes.xs),

                              // // Like and Bookmark icons row
                              // Row(
                              //   // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              //   children: [
                              //     PerfectBookmarkIcon(
                              //       placeId: place.id,
                              //       size: 35,
                              //     ),
                              //     CustomPlaceLikeButton(
                              //       placeId: place.id,
                              //       iconSize: AppSizes.iconMd,
                              //     ),
                              //   ],
                              // ),
                              const SizedBox(height: AppSizes.sm),

                              /// Creator Avatar and Name
                              GestureDetector(
                                onTap: () async {
                                  final creator = await UserRepository.instance
                                      .fetchUserById(place.userId);
                                  Get.to(
                                    () =>
                                        CreatorDetailsScreen(creator: creator),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: dark
                                            ? AppColors.darkGrey
                                            : AppColors.lightGrey,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          place.creatorAvatarUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Icon(
                                                    Icons.person,
                                                    size: 14,
                                                    color: dark
                                                        ? Colors.white60
                                                        : AppColors.darkGrey,
                                                  ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSizes.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            place.creatorName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium!
                                                .apply(
                                                  color: dark
                                                      ? AppColors.lightGrey
                                                      : AppColors.darkGrey,
                                                  fontSizeFactor: 1.0,
                                                ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // const SizedBox(height: AppSizes.xs),
                              const SizedBox(height: AppSizes.sm),

                              // Action buttons - Single row
                              Row(
                                children: [
                                  // Get Directions button
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => controller
                                          .getDirectionsToPlace(place),
                                      icon: Icon(
                                        Iconsax.routing,
                                        size: 16,
                                        color: dark
                                            ? AppColors.white
                                            : AppColors.primaryColor,
                                      ),
                                      label: Text(
                                        AppLocalizations.of(context).directions,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: dark
                                                  ? AppColors.white
                                                  : AppColors.primaryColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11,
                                            ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: AppSizes.sm,
                                          horizontal:
                                              AppSizes.xs, // Reduced padding
                                        ),
                                        side: BorderSide(
                                          color: AppColors.primaryColor,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.cardRadiusMd,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: AppSizes.sm),

                                  // View Details button
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => Get.to(
                                        () => PlaceDetailsScreen(place: place),
                                      ),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Container(
                                          height: 36,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                AppColors.primaryColor,
                                                AppColors.secondary,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.borderRadiusMd,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                AppLocalizations.of(
                                                  context,
                                                ).viewDetails,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge
                                                    ?.apply(
                                                      color: AppColors.white,
                                                      fontWeightDelta: 1,
                                                      fontSizeFactor:
                                                          0.9, // Smaller font
                                                    ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.arrow_forward_ios_rounded,
                                                size: 10,
                                                color: Colors.white.withValues(
                                                  alpha: 0.9,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
