import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/place/favourite_icon/place_like_button.dart';
import 'package:reviews_app/common/widgets/texts/category_name_text.dart';
import 'package:reviews_app/common/widgets/texts/place_title_text.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../data/repositories/user/user_repository.dart';
import '../../../features/review/screens/creator/creator_details.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/constants/sizes.dart';
import '../../../features/review/models/place_model.dart';
import '../images/place_image_slider.dart';
import 'favourite_icon/perfect_book_mark_icon.dart';
import 'rating/place_rating_badge.dart';
import 'package:reviews_app/common/widgets/animations/scale_button.dart';

class HorizontalPlaceCard extends StatelessWidget {
  final PlaceModel place;
  final double? height;
  final bool showEditOptions;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  final String? heroTag;

  const HorizontalPlaceCard({
    super.key,
    required this.place,
    this.heroTag,
    this.height = 180,
    this.showEditOptions = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    // const double cardWidth = 360;
    const double cardWidth = 365; // Slightly less than 360
    const double imageHeightRatio = 0.65;
    final double imageSectionWidth = cardWidth * imageHeightRatio;
    // final double detailsSectionWidth = cardWidth * (1 - imageHeightRatio);

    return ScaleButton(
      onPressed: () => Get.to(() => PlaceDetailsScreen(place: place)),
      child: Container(
        height: height,
        width: cardWidth,
        margin: const EdgeInsets.only(right: AppSizes.md),
        decoration: BoxDecoration(
          color: dark ? AppColors.darkerGrey : AppColors.light,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGrey.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// -- Thumbnail Image Section with Slider
            SizedBox(
              width: imageSectionWidth,
              child: Stack(
                children: [
                  /// Image Slider
                  Hero(
                    tag: heroTag ?? 'place_image_${place.id}',
                    child: PlaceImageSlider(
                      thumbnail: place.thumbnail,
                      images: place.images,
                      videos: place.videos,
                      width: imageSectionWidth,
                      height: double.infinity,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppSizes.cardRadiusLg),
                        bottomLeft: Radius.circular(AppSizes.cardRadiusLg),
                        topRight: Radius.circular(AppSizes.cardRadiusLg),
                        bottomRight: Radius.circular(AppSizes.cardRadiusLg),
                      ),
                      darkMode: dark,
                      showIndicators: (place.images?.length ?? 0) > 0,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      gradientStart: Alignment.topCenter,
                      gradientEnd: Alignment.bottomCenter,
                    ),
                  ),

                  /// -- Gradient Overlay (for title readability)
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          dark
                              ? AppColors.dark.withValues(alpha: 0.4)
                              : AppColors.black.withValues(alpha: 0.2),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppSizes.cardRadiusLg),
                        bottomLeft: Radius.circular(AppSizes.cardRadiusLg),
                        topRight: Radius.circular(AppSizes.cardRadiusLg),
                        bottomRight: Radius.circular(AppSizes.cardRadiusLg),
                      ),
                    ),
                  ),

                  /// -- Rating Badge (Top Left)
                  Positioned(
                    left: AppSizes.sm,
                    top: AppSizes.sm,
                    child: PlaceRatingBadge(rating: place.averageRating),
                  ),

                  /// -- Favourite Icon (Top Right)
                  Positioned(
                    right: AppSizes.sm,
                    top: AppSizes.sm,
                    child: CustomPlaceLikeButton(
                      placeId: place.id,
                      iconSize: AppSizes.iconMd,
                    ),
                  ),

                  /// -- Title and Bookmark (Bottom)
                  Positioned(
                    left: AppSizes.md,
                    right: AppSizes.md,
                    bottom: AppSizes.md,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Place Title (Left)
                        Expanded(
                          child: PlaceTitleText(
                            title: place.title,
                            location: place.address.shortAddress,
                            isVerified: true,
                            placeTitleSize: TextSizes.small,
                            isDarkBackground: true,
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Bookmark Icon (Right)
                        PerfectBookmarkIcon(
                          placeId: place.id,
                          size: AppSizes.iconLg,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// -- Details Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// -- Top part: Category, Description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CategoryNameText(
                            categoryId: place.categoryId,
                            textColor: dark
                                ? AppColors.textWhite
                                : AppColors.primaryColor,
                          ),
                          const SizedBox(height: AppSizes.xs),
                          Flexible(
                            child: Text(
                              place.description,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 4,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.darkGrey,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// Creator Avatar and Name
                    GestureDetector(
                      onTap: () async {
                        final creator = await UserRepository.instance
                            .fetchUserById(place.userId);

                        Get.to(() => CreatorDetailsScreen(creator: creator));
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.sm),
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
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.person,
                                        size: 12,
                                        color: dark
                                            ? Colors.white60
                                            : AppColors.darkGrey,
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.xs),
                            Expanded(
                              child: Text(
                                place.creatorName,
                                style: Theme.of(context).textTheme.labelMedium!
                                    .apply(
                                      color: dark
                                          ? AppColors.lightGrey
                                          : AppColors.darkGrey,
                                      // fontSizeFactor: 1.0,
                                      fontSizeFactor: 0.9, // Reduced from 1.0
                                    ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// -- View Details Button
                    SizedBox(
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
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppLocalizations.of(context).viewDetails,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.apply(
                                    color: AppColors.white,
                                    fontWeightDelta: 1,
                                    fontSizeFactor: 0.9, // Smaller font
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 10,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
