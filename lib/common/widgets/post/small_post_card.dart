import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/common/widgets/animations/scale_button.dart';
import 'package:get/get.dart';

class SmallPostCard extends StatelessWidget {
  const SmallPostCard({
    super.key,
    required this.post,
    this.onTap,
    this.heroTag,
  });

  final PostModel post;
  final VoidCallback? onTap;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final userId = PostController.instance.userController.user.value.id;
    final isSelf = post.userId == userId;

    return ScaleButton(
      onPressed:
          onTap ?? () => PostController.instance.showPostDetails(context, post),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? AppColors.darkerGrey : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: dark
                  ? Colors.black.withValues(alpha: 0.4)
                  : Colors.grey.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Mini Header (Avatar & Name)
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primaryColor,
                      backgroundImage: post.userAvatar.isNotEmpty
                          ? CachedNetworkImageProvider(post.userAvatar)
                          : null,
                      child: post.userAvatar.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 12,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      post.userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Media Section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Hero(
                  tag: heroTag ?? 'post_image_${post.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        _buildImage(),
                        _buildGradientOverlay(),
                        // Rating Tag
                        if (post.rating != null)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: _buildRatingTag(),
                          ),
                        // Media Badge
                        if (post.images.length + post.videos.length > 1)
                          Positioned(
                            top: 6,
                            left: 6,
                            child: _buildMediaBadge(),
                          ),
                        // Self Badge
                        if (isSelf)
                          Positioned(
                            bottom: 6,
                            right: 6,
                            child: _buildSelfBadge(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. Info Section
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (post.placeName != null)
                    Row(
                      children: [
                        const Icon(
                          Iconsax.location,
                          size: 10,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            post.placeName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.primaryColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // 4. Action Buttons (Like & Save)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 6.0,
              ),
              child: _buildActionButtons(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelfBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, color: Colors.white, size: 8),
          SizedBox(width: 2),
          Text(
            "YOU",
            style: TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return post.images.isNotEmpty
        ? CachedNetworkImage(
            imageUrl: post.images.first,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[200],
              child: const Icon(Iconsax.image, color: Colors.grey),
            ),
          )
        : Container(
            color: AppColors.primaryColor.withValues(alpha: 0.05),
            child: const Center(
              child: Icon(
                Iconsax.image,
                color: AppColors.primaryColor,
                size: 32,
              ),
            ),
          );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.2),
            Colors.transparent,
            Colors.transparent,
          ],
          stops: const [0.0, 0.4, 1.0],
        ),
      ),
    );
  }

  Widget _buildRatingTag() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Iconsax.star1, color: Colors.amber, size: 10),
              const SizedBox(width: 3),
              Text(
                post.rating!.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaBadge() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: const Icon(Iconsax.copy5, color: Colors.white, size: 10),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Obx(() {
      final controller = PostController.instance;
      final userId = controller.userController.user.value.id ?? '';
      final currentPost =
          controller.allPosts.firstWhereOrNull((p) => p.id == post.id) ?? post;
      final isLiked = currentPost.likedBy.contains(userId);
      final isSaved = currentPost.savedBy.contains(userId);

      return Row(
        children: [
          // Like Button
          GestureDetector(
            onTap: () {
              AppHelperFunctions.triggerHapticFeedback();
              controller.toggleLike(currentPost.id);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLiked ? Iconsax.heart5 : Iconsax.heart,
                  color: isLiked ? Colors.redAccent : Colors.grey,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${currentPost.likeCount}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Save Button
          GestureDetector(
            onTap: () {
              AppHelperFunctions.triggerHapticFeedback();
              controller.toggleSave(currentPost.id);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSaved ? Iconsax.archive_15 : Iconsax.archive_1,
                  color: isSaved ? AppColors.primaryColor : Colors.grey,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${currentPost.savedBy.length}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
