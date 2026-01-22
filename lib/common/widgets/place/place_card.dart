import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/dialogs/report_content_dialog.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/screens/place/edit_place.dart';
import 'package:reviews_app/common/widgets/place/favourite_icon/place_like_button.dart';
import 'package:reviews_app/common/widgets/texts/category_name_text.dart';
import 'package:reviews_app/common/widgets/texts/place_title_text.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../localization/app_localizations.dart';

import '../../../utils/constants/sizes.dart';
import '../../../data/repositories/authentication/authentication_repository.dart';
import '../../../features/review/models/place_model.dart';
import '../images/place_image_slider.dart';
import 'favourite_icon/perfect_book_mark_icon.dart';
import 'rating/place_rating_badge.dart';
import 'package:reviews_app/common/widgets/animations/scale_button.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';

class PlaceCard extends StatelessWidget {
  final PlaceModel place;
  final String? heroTag;
  final bool showEditOptions;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PlaceCard({
    super.key,
    required this.place,
    this.heroTag,
    this.showEditOptions = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    final userController = UserController.instance;

    return Obx(() {
      if (userController.isUserBlocked(place.userId)) {
        return const SizedBox.shrink();
      }

      return ScaleButton(
        onPressed: () => Get.to(() => PlaceDetailsScreen(place: place)),
        child: Container(
          decoration: BoxDecoration(
            color: dark ? AppColors.darkerGrey : AppColors.grey,
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                color: AppColors.dark.withValues(alpha: 0.1),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(
                height: 200,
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
                        height: 200,
                        borderRadius: BorderRadius.circular(
                          AppSizes.cardRadiusLg,
                        ),
                        darkMode: dark,
                        showIndicators: (place.images?.length ?? 0) > 0,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 5),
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

                    /// Rating Badge (Top Left)
                    Positioned(
                      left: AppSizes.md,
                      top: AppSizes.md,
                      child: PlaceRatingBadge(rating: place.averageRating),
                    ),

                    /// Like Button
                    Positioned(
                      top: AppSizes.sm,
                      right: AppSizes.sm,
                      child: CustomPlaceLikeButton(
                        placeId: place.id,
                        iconSize: AppSizes.iconMd,
                        showCounter: true,
                      ),
                    ),

                    /// Self Badge
                    // if (place.userId ==
                    //     (Get.isRegistered<UserController>()
                    //         ? UserController.instance.user.value.id
                    //         : ''))
                    //   Positioned(
                    //     top: 16,
                    //     left: 70, // Offset from rating badge
                    //     child: Container(
                    //       padding: const EdgeInsets.symmetric(
                    //         horizontal: 8,
                    //         vertical: 4,
                    //       ),
                    //       decoration: BoxDecoration(
                    //         color: AppColors.primaryColor,
                    //         borderRadius: BorderRadius.circular(12),
                    //         boxShadow: [
                    //           BoxShadow(
                    //             color: Colors.black.withValues(alpha: 0.2),
                    //             blurRadius: 4,
                    //             offset: const Offset(0, 2),
                    //           ),
                    //         ],
                    //       ),
                    //       child: Row(
                    //         mainAxisSize: MainAxisSize.min,
                    //         children: [
                    //           const Icon(
                    //             Icons.person,
                    //             color: Colors.white,
                    //             size: 10,
                    //           ),
                    //           const SizedBox(width: 4),
                    //           Text(
                    //             AppLocalizations.of(context).you,
                    //             style: const TextStyle(
                    //               color: Colors.white,
                    //               fontSize: 9,
                    //               fontWeight: FontWeight.w900,
                    //               letterSpacing: 0.5,
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),

                    /// Bottom Row Content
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
                              placeTitleSize: TextSizes.medium,
                              isDarkBackground: true,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: AppSizes.sm),
                          // Bookmark Icon (Right)
                          PerfectBookmarkIcon(placeId: place.id, size: 36),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppSizes.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Category Name
                          CategoryNameText(
                            categoryId: place.categoryId,
                            textColor: dark
                                ? AppColors.textWhite
                                : AppColors.primaryColor,
                          ),
                          const SizedBox(height: AppSizes.sm),

                          /// Creator Avatar and Name
                          GestureDetector(
                            onTap: () async {
                              final creator = await UserRepository.instance
                                  .fetchUserById(place.userId);
                              final tag =
                                  'creator_avatar_${place.userId}_${place.id}';
                              Get.to(
                                () => CreatorDetailsScreen(
                                  creator: creator,
                                  heroTag: tag,
                                ),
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
                                  child: Hero(
                                    tag:
                                        'creator_avatar_${place.userId}_${place.id}',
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
                                      if (place.viewCount > 0)
                                        Text(
                                          '${place.viewCount} ${AppLocalizations.of(context).views}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall!
                                              .apply(
                                                color: dark
                                                    ? AppColors.lightGrey
                                                    : AppColors.darkGrey,
                                                fontSizeFactor: 0.8,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),

                    /// -- View Details Button
                    /// -- View Details Button
                    Row(
                      children: [
                        _buildOptionsMenu(context, dark), // Moved here
                        const SizedBox(width: AppSizes.sm),
                        Container(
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
                            borderRadius: BorderRadius.circular(18),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md,
                          ),
                          child: Row(
                            children: [
                              Text(
                                AppLocalizations.of(context).viewDetails,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.apply(color: AppColors.white),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 12,
                                color: Colors.white.withValues(alpha: 0.9),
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
      );
    });
  }

  Widget _buildOptionsMenu(BuildContext context, bool dark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: 32,
          width: 32,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.more_vert_rounded,
                color: Colors.white,
                size: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: dark ? AppColors.darkContainer : AppColors.white,
              elevation: 4,
              onSelected: (value) async {
                switch (value) {
                  case 'edit':
                    if (onEdit != null) {
                      onEdit!();
                    } else {
                      Get.to(() => EditPlaceScreen(place: place));
                    }
                    break;
                  case 'delete':
                    if (onDelete != null) {
                      onDelete!();
                    } else {
                      final controller = Get.put(PlaceController());
                      controller.deletePlace(place);
                    }
                    break;
                  case 'report':
                    await Get.bottomSheet(
                      ReportContentDialog(
                        contentId: place.id,
                        contentType: 'place',
                      ),
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                    );
                    break;
                  case 'block':
                    final userController = UserController.instance;
                    if (userController.isAuthenticatedAndProceed(context)) {
                      await userController.blockUser(place.userId);
                    }
                    break;
                }
              },
              itemBuilder: (BuildContext context) {
                final isOwner =
                    place.userId == AuthenticationRepository.instance.getUserID;

                if (isOwner) {
                  return [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 18),
                          const SizedBox(width: 8),
                          Text(txt.edit),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 18),
                          SizedBox(width: 8),
                          Text(txt.delete, style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ];
                } else {
                  return [
                    PopupMenuItem(
                      value: 'report',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_rounded,
                            color: Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context).reportPlace),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'block',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.block_rounded,
                            color: Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(AppLocalizations.of(context).blockUser),
                        ],
                      ),
                    ),
                  ];
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
