import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/place/favourite_icon/perfect_book_mark_icon.dart';
import 'package:reviews_app/common/widgets/texts/category_name_text.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../utils/constants/sizes.dart';
import '../../../features/review/models/place_model.dart';
import '../images/place_image_slider.dart';
import '../texts/place_title_text.dart';
import 'favourite_icon/place_like_button.dart';
import 'rating/place_rating_badge.dart';
import 'package:reviews_app/common/widgets/animations/scale_button.dart';

class SmallPlaceCard extends StatelessWidget {
  final PlaceModel place;
  final String? heroTag;
  const SmallPlaceCard({super.key, required this.place, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    return Obx(() {
      if (UserController.instance.isUserBlocked(place.userId)) {
        return const SizedBox.shrink();
      }
      return ScaleButton(
        onPressed: () => Get.to(() => PlaceDetailsScreen(place: place)),
        child: Container(
          width: 150,
          decoration: BoxDecoration(
            color: dark
                ? AppColors.darkerGrey
                : AppColors.grey.withValues(alpha: 0.50),
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
            boxShadow: [
              BoxShadow(
                blurRadius: 6,
                color: dark
                    ? AppColors.dark.withValues(alpha: 0.60)
                    : AppColors.grey.withValues(alpha: 0.80),
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,

            children: [
              /// -- Thumbnail Image with Slider
              SizedBox(
                height: 150,
                width: double.infinity,
                child: Stack(
                  children: [
                    /// Image Slider
                    Hero(
                      tag: heroTag ?? 'place_image_${place.id}',
                      child: PlaceImageSlider(
                        thumbnail: place.thumbnail,
                        images: place.images,
                        videos: place.videos,
                        width: double.infinity,
                        height: 150,
                        borderRadius: BorderRadius.circular(
                          AppSizes.cardRadiusLg,
                        ),
                        darkMode: dark,
                        showIndicators: false,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 3),
                        gradientStart: Alignment.topCenter,
                        gradientEnd: Alignment.bottomCenter,
                      ),
                    ),

                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppSizes.cardRadiusLg,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.6),
                            ],
                            stops: const [0.5, 1.0],
                          ),
                        ),
                      ),
                    ),

                    /// -- Rating (Top Left)
                    Positioned(
                      left: AppSizes.sm,
                      top: AppSizes.sm,
                      child: PlaceRatingBadge(
                        rating: place.averageRating,
                        isSmall: true,
                      ),
                    ),

                    /// -- Bookmark (Top Right)
                    Positioned(
                      right: AppSizes.sm,
                      top: AppSizes.sm,
                      child: PerfectBookmarkIcon(placeId: place.id, size: 32),
                    ),

                    /// -- Like Button (Bottom Left)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: CustomPlaceLikeButton(
                        placeId: place.id,
                        iconSize: AppSizes.iconSm,
                        showCounter: false,
                      ),
                    ),
                  ],
                ),
              ),

              /// -- Category & View Details
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm,
                  vertical: AppSizes.xs,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// -- Category Text
                    Expanded(
                      child: CategoryNameText(
                        categoryId: place.categoryId,
                        textColor: dark
                            ? AppColors.textWhite
                            : AppColors.primaryColor,
                      ),
                    ),

                    /// -- Subtle arrow indicator
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: dark ? AppColors.darkGrey : AppColors.lightGrey,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),

              /// -- Title and Location
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
                child: PlaceTitleText(
                  title: place.title,
                  location: place.address.shortAddress,
                  isDarkBackground: false,
                  isVerified: true,
                  placeTitleSize: TextSizes.small,
                  maxLines: 2,
                  titleColor: dark ? AppColors.light : AppColors.dark,
                ),
              ),

              /// Creator Avatar and Name
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.sm,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dark ? AppColors.darkGrey : AppColors.lightGrey,
                      ),
                      child: Hero(
                        tag: '${heroTag ?? "creator"}_avatar_${place.userId}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: Image.network(
                            place.creatorAvatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.person,
                              size: 12,
                              color: dark ? Colors.white60 : AppColors.darkGrey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.xs),
                    Expanded(
                      child: Text(
                        place.creatorName,
                        style: Theme.of(context).textTheme.labelSmall!.apply(
                          color: dark
                              ? AppColors.lightGrey
                              : AppColors.darkGrey,
                          fontSizeFactor: 0.9,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
