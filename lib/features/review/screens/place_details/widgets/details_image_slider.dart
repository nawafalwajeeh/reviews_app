import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:reviews_app/common/widgets/place/favourite_icon/perfect_book_mark_icon.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/custom_shapes/curved_edges/curved_edges_widget.dart';
import 'package:reviews_app/common/widgets/images/rounded_image.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

import '../../../../../common/widgets/place/favourite_icon/place_like_button.dart';
import '../../../controllers/images_controller.dart';
import '../../../controllers/review_controller.dart';
import '../../../models/place_model.dart';
import 'package:reviews_app/common/widgets/video/video_player_widget.dart';
import '../../gallery/image_viewer_screen.dart';

class PlaceImageSlider extends StatelessWidget {
  final PlaceModel place;
  final String? heroTag;

  const PlaceImageSlider({super.key, required this.place, this.heroTag});

  // Static cache for video thumbnails to avoid regenerations across rebuilds
  static final Map<String, Uint8List> _thumbnailCache = {};

  Future<Uint8List?> _getVideoThumbnailData(String url) async {
    if (_thumbnailCache.containsKey(url)) {
      return _thumbnailCache[url];
    }

    try {
      final uint8list = await VideoThumbnail.thumbnailData(
        video: url,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 256, // Lower resolution for thumbnail strip
        quality: 30, // Low quality to keep memory usage minimal
      );

      if (uint8list != null) {
        _thumbnailCache[url] = uint8list;
      }
      return uint8list;
    } catch (e) {
      debugPrint("Error generating video thumbnail: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ImagesController.instance;
    // Merge images and videos
    final images = controller.getAllPlaceImages(place);
    final videos = place.videos;
    final allMedia = [...images, ...videos];

    final dark = AppHelperFunctions.isDarkMode(context);
    // Get the ReviewController for this place
    final reviewController = Get.find<ReviewController>(tag: place.id);

    return Column(
      // Use Column to stack the header and the slider vertically
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCurvedEdgesWidget(
          child: Container(
            height: 400, // Fixed height for the main image area
            color: dark ? AppColors.darkerGrey : AppColors.light,
            child: Stack(
              // Use Stack for the overlaying elements
              children: [
                /// Main Large Image / Video
                Positioned.fill(
                  child: Hero(
                    tag: heroTag ?? 'place_image_${place.id}',
                    child: Obx(() {
                      final selectedMedia = controller.selectedPlaceImage.value;

                      // Check if it's a video
                      if (videos.contains(selectedMedia)) {
                        return VideoPlayerWidget(
                          videoUrl: selectedMedia,
                          autoPlay: true,
                          looping: true,
                          fit: BoxFit.cover,
                          showCustomControls:
                              false, // User requested no buttons in slider
                          bottomPadding: 50, // More padding for deep curve
                        );
                      }

                      return InkWell(
                        onTap: () =>
                            controller.showEnlargedImage(selectedMedia),
                        child: CachedNetworkImage(
                          imageUrl: selectedMedia,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error, size: 60),
                          progressIndicatorBuilder: (_, _, progress) =>
                              CircularProgressIndicator(
                                value: progress.progress,
                                color: AppColors.primaryColor,
                              ),
                        ),
                      );
                    }),
                  ),
                ),

                /// Gradient Overlay (for text readability)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.1),
                            Colors.black.withValues(alpha: 0.5),
                          ],
                          stops: const [0.6, 0.8, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),

                /// AppBar Icons
                CustomAppBar(
                  showBackArrow: true,
                  // actions: [AppFavouriteIcon(placeId: place.id)],
                  actions: [
                    CustomPlaceLikeButton(
                      placeId: place.id,
                      iconSize: AppSizes.iconLg,
                    ),
                    // PopupMenuButton<String>(
                    //   icon: const Icon(Icons.more_vert, color: Colors.white),
                    //   onSelected: (value) async {
                    //     final userController = UserController.instance;
                    //     switch (value) {
                    //       case 'edit':
                    //         Get.to(() => EditPlaceScreen(place: place));
                    //         break;
                    //       case 'delete':
                    //         final controller = Get.put(PlaceController());
                    //         controller.deletePlace(place);
                    //         break;
                    //       case 'report':
                    //         await Get.bottomSheet(
                    //           ReportContentDialog(
                    //             contentId: place.id,
                    //             contentType: 'place',
                    //           ),
                    //           isScrollControlled: true,
                    //           backgroundColor: Colors.transparent,
                    //         );
                    //         break;
                    //       case 'block':
                    //         if (userController.isAuthenticatedAndProceed(
                    //           context,
                    //         )) {
                    //           await userController.blockUser(place.userId);
                    //         }
                    //         break;
                    //     }
                    //   },
                    //   itemBuilder: (BuildContext context) {
                    //     final isOwner =
                    //         place.userId ==
                    //         AuthenticationRepository.instance.getUserID;
                    //     final localizations = AppLocalizations.of(context);

                    //     if (isOwner ||
                    //         UserController.instance.user.value.isAdmin) {
                    //       return [
                    //         if (isOwner) // Only owner can edit for now, or admin too if desired (but stick to delete as requested)
                    //           PopupMenuItem(
                    //             value: 'edit',
                    //             child: Row(
                    //               children: [
                    //                 const Icon(Icons.edit, size: 18),
                    //                 const SizedBox(width: 8),
                    //                 Text(localizations.edit),
                    //               ],
                    //             ),
                    //           ),
                    //         PopupMenuItem(
                    //           value: 'delete',
                    //           child: Row(
                    //             children: [
                    //               const Icon(
                    //                 Icons.delete,
                    //                 color: Colors.red,
                    //                 size: 18,
                    //               ),
                    //               const SizedBox(width: 8),
                    //               Text(
                    //                 localizations.delete,
                    //                 style: const TextStyle(color: Colors.red),
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //       ];
                    //     } else {
                    //       return [
                    //         PopupMenuItem(
                    //           value: 'report',
                    //           child: Row(
                    //             children: [
                    //               const Icon(
                    //                 Icons.flag_rounded,
                    //                 color: Colors.orange,
                    //                 size: 18,
                    //               ),
                    //               const SizedBox(width: 8),
                    //               Text(localizations.reportPlace),
                    //             ],
                    //           ),
                    //         ),
                    //         PopupMenuItem(
                    //           value: 'block',
                    //           child: Row(
                    //             children: [
                    //               const Icon(
                    //                 Icons.block_rounded,
                    //                 color: Colors.red,
                    //                 size: 18,
                    //               ),
                    //               const SizedBox(width: 8),
                    //               Text(localizations.blockUser),
                    //             ],
                    //           ),
                    //         ),
                    //       ];
                    //     }
                    //   },
                    // ),
                  ],
                ),

                // /// Custom AppBar with Like Button
                // Positioned(
                //   top: MediaQuery.of(context).padding.top,
                //   left: 0,
                //   right: 0,
                //   child: Container(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: AppSizes.defaultSpace,
                //       vertical: AppSizes.sm,
                //     ),
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //       children: [
                //         // Back Button
                //         Container(
                //           width: 40,
                //           height: 40,
                //           decoration: BoxDecoration(
                //             color: Colors.black.withValues(alpha: 0.4),
                //             shape: BoxShape.circle,
                //           ),
                //           child: IconButton(
                //             onPressed: () => Get.back(),
                //             icon: const Icon(
                //               Icons.arrow_back_ios_rounded,
                //               color: Colors.white,
                //               size: 20,
                //             ),
                //             padding: EdgeInsets.zero,
                //             splashRadius: 20,
                //           ),
                //         ),

                //         // Like Button with Counter
                //         // AppBarLikeButton(placeId: place.id),
                //       ],
                //     ),
                //   ),
                // ),

                /// Title and Rating - Use Obx for reactive updates
                // Positioned(
                //   left: AppSizes.defaultSpace,
                //   bottom: AppSizes.defaultSpace,
                //   right: AppSizes.defaultSpace,
                //   child: Obx(() {
                //     // Use reactive data from ReviewController if available, otherwise use initial place data
                //     final currentRating =
                //         reviewController.currentPlaceRating.value > 0
                //         ? reviewController.currentPlaceRating.value
                //         : place.averageRating;

                //     final currentReviewsCount =
                //         reviewController.currentPlaceReviewsCount.value > 0
                //         ? reviewController.currentPlaceReviewsCount.value
                //         : place.reviewsCount;

                //     return Column(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //         PlaceTitleText(
                //           title: place.title,
                //           location: place.address.toString(),
                //           isVerified: true,
                //           isDarkBackground: true,
                //           placeTitleSize: TextSizes.large,
                //           maxLines: 2,
                //         ),
                //         const SizedBox(height: AppSizes.sm),
                //         Row(
                //           children: [
                //             const Icon(
                //               Icons.star,
                //               color: Colors.amber,
                //               size: 20,
                //             ),
                //             const SizedBox(width: AppSizes.xs),
                //             Text(
                //               // '${currentRating.toStringAsFixed(1)} ($currentReviewsCount reviews)',
                //               '${currentRating.toStringAsFixed(1)} ($currentReviewsCount ${AppLocalizations.of(context).reviews})',
                //               style: Theme.of(context).textTheme.bodyLarge!
                //                   .copyWith(color: Colors.white),
                //             ),
                //           ],
                //         ),
                //       ],
                //     );
                //   }),
                // ),

                /// Add this at the end (so it's on top):
                Positioned(
                  // left: AppSizes.defaultSpace,
                  // left: AppSizes.defaultSpace,
                  left: 15,
                  bottom: AppSizes.defaultSpace,
                  child: Obx(() {
                    final media = controller.selectedPlaceImage.value;
                    // Removed check to hide enlarge button for videos
                    // return Container(
                    //   decoration: BoxDecoration(
                    //     color: AppColors.dark.withValues(alpha: 0.6),
                    //     shape: BoxShape.circle,
                    //   ),
                    //   child: FloatingActionButton.small(
                    //     heroTag: 'enlarge-image-fab',
                    //     backgroundColor: Colors.transparent,
                    //     // onPressed: () => controller.showEnlargedImage(image),
                    //     onPressed: () => _showEnlargedImage(context, media),
                    //     child: const Icon(
                    //       Icons.fullscreen,
                    //       color: Colors.white,
                    //       size: 30,
                    //     ),
                    //   ),
                    // );

                    return Container(
                      height: 45,
                      width: 45,
                      decoration: BoxDecoration(
                        color: AppColors.dark.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () => _showEnlargedImage(context, media),
                        icon: const Icon(
                          Icons.fullscreen,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                    );
                  }),
                ),

                Positioned(
                  right: 15,
                  bottom: AppSizes.defaultSpace,
                  child: PerfectBookmarkIcon(placeId: place.id, size: 45),
                ),
              ],
            ),
          ),
        ),

        /// -- Image slider
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
          child: SizedBox(
            height: 120, // Slider height
            child: ListView.separated(
              // itemCount: place.images.length, // Use actual image count
              itemCount: allMedia.length,
              shrinkWrap: true,
              scrollDirection: Axis.horizontal,
              physics: const AlwaysScrollableScrollPhysics(),
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AppSizes.spaceBtwItems),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ), // Horizontal spacing
              itemBuilder: (_, index) {
                // final imageUrl = place.images[index];
                final mediaUrl = allMedia[index];
                final isVideo = videos.contains(mediaUrl);

                return Obx(() {
                  final imageSelected =
                      controller.selectedPlaceImage.value == mediaUrl;
                  return GestureDetector(
                    onTap: () => controller.selectedPlaceImage.value = mediaUrl,
                    child: Stack(
                      children: [
                        AppRoundedImage(
                          width: 160,
                          height: 120,
                          backgroundColor: dark
                              ? AppColors.dark
                              : AppColors.white,
                          border: Border.all(
                            color: imageSelected
                                ? AppColors.primaryColor
                                : Colors.transparent,
                          ),
                          padding: const EdgeInsets.all(AppSizes.xs),
                          isNetworkImage: !isVideo,
                          fit: BoxFit.cover,
                          imageUrl: isVideo ? '' : mediaUrl,
                          // For video, we pass null/empty to AppRoundedImage and use child for thumbnail
                          child: isVideo
                              ? FutureBuilder<Uint8List?>(
                                  future: _getVideoThumbnailData(mediaUrl),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                            ConnectionState.done &&
                                        snapshot.data != null) {
                                      return Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.cover,
                                        width: 160,
                                        height: 120,
                                      );
                                    }
                                    return Container(
                                      color: Colors.black26,
                                      child: const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : null,
                        ),
                        if (isVideo)
                          Positioned.fill(
                            child: Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showEnlargedImage(BuildContext context, String imageUrl) {
    final controller = ImagesController.instance;
    final videos = place.videos;

    // We need to pass all media to the viewer, not just images
    final images = controller.getAllPlaceImages(place); // This is just images?
    final allMedia = [...images, ...videos];

    final currentIndex = allMedia.indexOf(imageUrl);

    Get.to(
      () => ImageViewerScreen(
        imageUrls: allMedia,
        initialIndex: currentIndex,
        title: place.title,
        subtitle: place.address.toString(),
        rating: place.averageRating,
        isVideoList: allMedia
            .map((url) => videos.contains(url))
            .toList(), // Pass video flags
      ),
    );
  }
}
