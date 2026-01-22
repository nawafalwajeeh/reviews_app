import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import 'package:carousel_slider/carousel_slider.dart';

// Your project imports
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/features/review/models/place_model.dart';

import '../../../features/review/screens/place_details/place_details.dart';
import '../../../localization/app_localizations.dart';

import 'package:reviews_app/common/widgets/animations/scale_button.dart';
import 'package:reviews_app/common/widgets/dialogs/report_content_dialog.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';

class PostCard extends StatelessWidget {
  PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onCommentTap,
    this.heroTag,
  });

  final PostModel post;
  final VoidCallback? onTap;
  final VoidCallback? onCommentTap;
  final String? heroTag;

  // Reactive index for carousel dots
  final RxInt _currentImageIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    final controller = PostController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);
    final txt = AppLocalizations.of(context);

    return Obx(() {
      // Content Filtering
      if (controller.userController.isUserBlocked(post.userId)) {
        return const SizedBox.shrink();
      }

      // Lookup latest reactive state
      final currentPost =
          controller.allPosts.firstWhereOrNull((p) => p.id == post.id) ?? post;
      final userId = controller.userController.user.value.id ?? '';
      final isLiked = currentPost.likedBy.contains(userId);
      final isSaved = currentPost.savedBy.contains(userId);

      return ScaleButton(
        onPressed:
            onTap ?? () => controller.showPostDetails(context, currentPost),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: dark ? AppColors.darkerGrey : Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: dark
                    ? Colors.black.withValues(alpha: 0.4)
                    : Colors.grey.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- 1. NEW TOP HEADER SECTION ---
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 12.0,
                    left: 4,
                    right: 4,
                  ),
                  child: _buildHeader(context, currentPost, dark, txt),
                ),

                // --- 2. MEDIA SECTION ---
                SizedBox(
                  height: 240,
                  child: Stack(
                    children: [
                      // Carousel (Unified Images + Videos)
                      Hero(
                        tag: heroTag ?? 'post_image_${post.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: CarouselSlider.builder(
                            options: CarouselOptions(
                              height: 240,
                              viewportFraction: 1.0,
                              autoPlay:
                                  (currentPost.images.length +
                                      currentPost.videos.length) >
                                  1,
                              onPageChanged: (index, reason) =>
                                  _currentImageIndex.value = index,
                            ),
                            itemCount:
                                currentPost.images.length +
                                currentPost.videos.length,
                            itemBuilder: (context, index, realIndex) {
                              final isImage = index < currentPost.images.length;
                              if (isImage) {
                                return CachedNetworkImage(
                                  imageUrl: currentPost.images[index],
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  memCacheWidth:
                                      AppHelperFunctions.getImageQualitySize(), // Dynamic quality
                                  placeholder: (context, url) =>
                                      Container(color: Colors.grey[200]),
                                  errorWidget: (context, url, error) =>
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.grey,
                                      ),
                                );
                              } else {
                                // Video Placeholder for Feed (High Performance)
                                final videoUrl = currentPost
                                    .videos[index - currentPost.images.length];
                                return _buildVideoPlaceholder(
                                  videoUrl,
                                  dark,
                                  txt,
                                );
                              }
                            },
                          ),
                        ),
                      ),

                      // Dot Indicator
                      if ((currentPost.images.length +
                              currentPost.videos.length) >
                          1)
                        Positioned(
                          bottom: 12,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              currentPost.images.length +
                                  currentPost.videos.length,
                              (index) => Obx(
                                () => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: _currentImageIndex.value == index
                                      ? 16.0
                                      : 6.0,
                                  height: 6.0,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 3.0,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.white.withOpacity(
                                      _currentImageIndex.value == index
                                          ? 0.9
                                          : 0.4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Location Badge
                      if (currentPost.placeId?.isNotEmpty ?? false)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: _buildLocationBadge(currentPost),
                        ),

                      // Self Badge
                      if (currentPost.userId == userId)
                        Positioned(
                          top: 12,
                          right: currentPost.userId == userId
                              ? 60
                              : 12, // Offset if bookmark is there
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  txt.you, // Using "You" from localizations
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Bookmark Toggle
                      Positioned(
                        top: 12,
                        right: 12,
                        child: _buildGlassButton(
                          icon: isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isSaved
                              ? AppColors.primaryColor
                              : Colors.white,
                          onPressed: () {
                            AppHelperFunctions.triggerHapticFeedback();
                            controller.toggleSave(currentPost.id);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // --- 3. CONTENT SECTION ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentPost.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentPost.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: dark ? Colors.grey[400] : Colors.grey[600],
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // --- 4. ENGAGEMENT BAR ---
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      _buildEngagementItem(
                        icon: isLiked ? Iconsax.heart5 : Iconsax.heart,
                        color: isLiked ? Colors.redAccent : Colors.grey,
                        count: currentPost.likeCount,
                        onTap: () {
                          AppHelperFunctions.triggerHapticFeedback();
                          controller.toggleLike(currentPost.id);
                        },
                        onCountTap: () => currentPost.likeCount > 0
                            ? controller.showLikesBottomSheet(currentPost)
                            : null,
                      ),
                      const SizedBox(width: 24),
                      _buildEngagementItem(
                        icon: Iconsax.message,
                        color: Colors.grey,
                        count:
                            currentPost.commentCount + currentPost.repliesCount,
                        onTap: onCommentTap ?? () {},
                      ),
                      const SizedBox(width: 24),
                      // Save button
                      _buildEngagementItem(
                        icon: isSaved ? Iconsax.archive_15 : Iconsax.archive_1,
                        color: isSaved ? AppColors.primaryColor : Colors.grey,
                        count: currentPost.savedBy.length,
                        onTap: () {
                          AppHelperFunctions.triggerHapticFeedback();
                          controller.toggleSave(currentPost.id);
                        },
                      ),
                      const SizedBox(width: 24),
                      GestureDetector(
                        onTap: () => controller.sharePost(currentPost),
                        child: const Icon(
                          Iconsax.export,
                          color: Colors.grey,
                          size: 24, // Increased
                        ),
                      ),
                      const Spacer(),
                      Text(
                        txt.formatTimeAgo(currentPost.timestamp),
                        style: TextStyle(color: Colors.grey[500], fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // --- COMPONENT HELPERS ---

  Widget _buildHeader(
    BuildContext context,
    PostModel post,
    bool dark,
    AppLocalizations txt,
  ) {
    final creatorsController = CreatorsController.instance;
    final creatorUser = creatorsController.allCreators.firstWhereOrNull(
      (u) => u.id == post.userId,
    );

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            if (creatorUser != null) {
              final tag = 'creator_avatar_${post.userId}_${post.id}';
              Get.to(
                () => CreatorDetailsScreen(creator: creatorUser, heroTag: tag),
              );
            }
          },
          child: Hero(
            tag: 'creator_avatar_${post.userId}_${post.id}',
            child: CircleAvatar(
              radius: 20,
              backgroundImage: post.userAvatar.isNotEmpty
                  ? CachedNetworkImageProvider(post.userAvatar)
                  : null,
              child: post.userAvatar.isEmpty
                  ? const Icon(Icons.person, size: 18)
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  if (creatorUser != null) {
                    final tag = 'creator_avatar_${post.userId}_${post.id}';
                    Get.to(
                      () => CreatorDetailsScreen(
                        creator: creatorUser,
                        heroTag: tag,
                      ),
                    );
                  }
                },
                child: Text(
                  post.userName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (post.rating != null)
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      post.rating!.toStringAsFixed(1),
                      style: TextStyle(
                        color: dark ? Colors.grey[400] : Colors.grey[600],
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        _buildOptionsMenu(context, post, dark, txt),
      ],
    );
  }

  Widget _buildOptionsMenu(
    BuildContext context,
    PostModel post,
    bool dark,
    AppLocalizations txt,
  ) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: dark ? Colors.white : Colors.black),
      onSelected: (value) async {
        switch (value) {
          case 'delete':
            Get.defaultDialog(
              title: txt.deletePost, // Need to verify key
              middleText: txt.deletePostConfirmation, // Need to verify key
              textConfirm: txt.yes,
              textCancel: txt.no,
              confirmTextColor: Colors.white,
              onConfirm: () {
                Get.back();
                PostController.instance.deletePostById(post.id);
              },
            );
            break;
          case 'report':
            await Get.bottomSheet(
              ReportContentDialog(contentId: post.id, contentType: 'post'),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
            break;
          case 'block':
            final userController = UserController.instance;
            if (userController.isAuthenticatedAndProceed(context)) {
              await userController.blockUser(post.userId);
            }
            break;
        }
      },
      itemBuilder: (BuildContext context) {
        final currentUserId = AuthenticationRepository.instance.getUserID;
        final isAuthor = currentUserId == post.userId;

        if (isAuthor) {
          return [
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    txt.delete,
                    style: const TextStyle(color: Colors.red),
                  ), // Use txt.delete if deletePost doesn't exist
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
                  Text(txt.reportIssues),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  const Icon(Icons.block_rounded, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Text(txt.blockUser),
                ],
              ),
            ),
          ];
        }
      },
    );
  }

  Widget _buildVideoPlaceholder(
    String videoUrl,
    bool dark,
    AppLocalizations txt,
  ) {
    return Container(
      width: double.infinity,
      color: Colors.black,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // If we had video thumbnails, we would show them here
          // For now, a clean dark background with a play icon
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.grey[900]!, Colors.black],
              ),
            ),
          ),
          Icon(
            Iconsax.video_play5,
            color: Colors.white.withValues(alpha: 0.8),
            size: 50,
          ),
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                // 'Video',
                txt.video,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationBadge(PostModel post) {
    return GestureDetector(
      onTap: () => Get.to(
        () => PlaceDetailsScreen(
          place: PlaceModel.empty().copyWith(
            id: post.placeId!,
            title: post.placeName ?? '',
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Colors.black.withValues(alpha: 0.4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primaryColor,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  '@${post.placeName}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildEngagementItem({
    required IconData icon,
    required Color color,
    required int count,
    required VoidCallback onTap,
    VoidCallback? onCountTap,
  }) {
    return Row(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Icon(icon, color: color, size: 26), // Increased size
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: onCountTap,
          child: Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontSize: 15, // Increased size
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
