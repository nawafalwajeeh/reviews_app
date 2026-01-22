import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/common/widgets/video/video_player_widget.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/models/post_comment_model.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/features/review/screens/gallery/image_viewer_screen.dart';
import 'package:reviews_app/features/review/screens/posts/widgets/recursive_comment_widget.dart';
import 'package:readmore/readmore.dart';
import 'package:reviews_app/common/widgets/effects/glowing_wrapper.dart';
import 'package:reviews_app/features/review/models/reply_model.dart';
import 'package:reviews_app/common/widgets/dialogs/report_content_dialog.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';

class PostDetailSheet extends StatefulWidget {
  const PostDetailSheet({
    super.key,
    required this.post,
    required this.controller,
    this.scrollToComments = false,
  });

  final PostModel post;
  final PostController controller;
  final bool scrollToComments;

  @override
  State<PostDetailSheet> createState() => _PostDetailSheetState();
}

class _PostDetailSheetState extends State<PostDetailSheet> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Schedule all state-modifying operations for after build completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Record view
      widget.controller.recordPostView(widget.post);

      // Initial Fetch
      if (widget.controller.postComments[widget.post.id] == null ||
          widget.controller.postComments[widget.post.id]!.isEmpty) {
        widget.controller.fetchComments(widget.post.id);
      }

      // Scroll to comments if needed
      if (widget.scrollToComments) {
        _animateToComments();
      }
    });
  }

  void _animateToComments() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    return StreamBuilder<PostModel?>(
      stream: widget.controller.streamPost(widget.post.id),
      builder: (context, snapshot) {
        // Use latest data from stream, fallback to initial post data
        final currentPost = snapshot.data ?? widget.post;

        return Container(
          decoration: BoxDecoration(
            color: dark ? AppColors.dark : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: CustomScrollView(
                    controller: scrollController,
                    slivers: [
                      SliverAppBar(
                        expandedHeight: 320,
                        automaticallyImplyLeading: false,
                        flexibleSpace: _buildDetailImageGallery(currentPost),
                        backgroundColor: Colors.transparent,
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.all(AppSizes.defaultSpace),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            Row(
                              children: [
                                Expanded(child: _buildUserInfoRow(currentPost)),
                                if (currentPost.userId ==
                                    widget
                                        .controller
                                        .userController
                                        .user
                                        .value
                                        .id)
                                  _buildPostMenu(
                                    currentPost,
                                    widget.controller,
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.lg),
                            Text(
                              currentPost.content,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.copyWith(height: 1.6),
                            ),
                            const SizedBox(height: AppSizes.lg),
                            if (currentPost.categories.isNotEmpty)
                              _buildCategories(currentPost),
                            if (currentPost.placeId != null &&
                                currentPost.placeId!.isNotEmpty)
                              _buildPlaceLink(currentPost, widget.controller),
                            _buildPostStats(currentPost, widget.controller),
                            const SizedBox(height: AppSizes.xl),
                            // ... rest of the static parts (comments etc)
                            Text(
                              AppLocalizations.of(context).comments,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Obx(() {
                              final comments =
                                  widget.controller.postComments[currentPost
                                      .id] ??
                                  [];
                              if (comments.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Center(
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      ).noCommentsYet,
                                    ),
                                  ),
                                );
                              }
                              return Column(
                                children: comments
                                    .map(
                                      (comment) => _CommentItemWidget(
                                        comment: comment,
                                        postId: currentPost.id,
                                        controller: widget.controller,
                                        highlightId: widget
                                            .controller
                                            .notificationController
                                            .highlightId
                                            .value,
                                      ),
                                    )
                                    .toList(),
                              );
                            }),
                            const SizedBox(height: 100),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _CommentInputField(
                postId: currentPost.id,
                controller: widget.controller,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailImageGallery(PostModel post) {
    if (widget.post.images.isEmpty && widget.post.videos.isEmpty) {
      return Container(
        color: AppColors.primaryColor.withValues(alpha: 0.1),
        child: Center(
          child: Icon(Icons.image, size: 60, color: AppColors.primaryColor),
        ),
      );
    }

    final totalItems = widget.post.images.length + widget.post.videos.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Hero(
        tag: 'post_image_${post.id}',
        child: CarouselSlider.builder(
          options: CarouselOptions(
            height: 300,
            autoPlay: false,
            enlargeCenterPage: true,
            viewportFraction: 1.0,
          ),
          itemCount: totalItems,
          itemBuilder: (context, index, realIndex) {
            final isImage = index < widget.post.images.length;
            final url = isImage
                ? widget.post.images[index]
                : widget.post.videos[index - widget.post.images.length];

            return Stack(
              children: [
                GestureDetector(
                  onTap: () => Get.to(
                    () => ImageViewerScreen(
                      imageUrls: [...widget.post.images, ...widget.post.videos],
                      initialIndex: index,
                      isVideoList: [
                        ...List.filled(widget.post.images.length, false),
                        ...List.filled(widget.post.videos.length, true),
                      ],
                      title: widget.post.title,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: isImage
                        ? CachedNetworkImage(
                            imageUrl: url,
                            width: double.infinity,
                            height: 300,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                Container(color: Colors.grey.shade200),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.error,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : VideoPlayerWidget(
                            videoUrl: url,
                            autoPlay: false,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),

                // Overlay Buttons
                Positioned(
                  top: 12,
                  right: 12,
                  child: Column(
                    children: [
                      _buildGalleryActionButton(
                        icon: Iconsax.received,
                        onTap: () =>
                            widget.controller.downloadMedia(url, !isImage),
                      ),
                      const SizedBox(height: 8),
                      _buildGalleryActionButton(
                        icon: Iconsax.export,
                        onTap: () => widget.controller.shareMedia(url),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGalleryActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildUserInfoRow(PostModel post) {
    final creatorsController = CreatorsController.instance;
    final currentUserId = AuthenticationRepository.instance.getUserID;
    final isCurrentUser = widget.post.userId == currentUserId;

    final creatorUser = creatorsController.allCreators.firstWhereOrNull(
      (u) => u.id == widget.post.userId,
    );

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            if (creatorUser != null) {
              Get.to(() => CreatorDetailsScreen(creator: creatorUser));
            }
          },
          child: Hero(
            tag: 'creator_avatar_${widget.post.userId}',
            child: CircleAvatar(
              radius: 24,
              backgroundImage: widget.post.userAvatar.isNotEmpty
                  ? CachedNetworkImageProvider(widget.post.userAvatar)
                  : null,
              child: widget.post.userAvatar.isEmpty
                  ? const Icon(Icons.person, size: 20)
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (creatorUser != null) {
                Get.to(() => CreatorDetailsScreen(creator: creatorUser));
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.post.userName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatTimestamp(widget.post.timestamp),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (!isCurrentUser)
          Obx(() {
            final isFollowing = creatorsController.isFollowing(
              widget.post.userId,
            );
            return TextButton(
              onPressed: () =>
                  creatorsController.toggleFollow(widget.post.userId),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                backgroundColor: isFollowing
                    ? Colors.transparent
                    : AppColors.primaryColor.withValues(alpha: 0.1),
              ),
              child: Text(
                isFollowing
                    ? AppLocalizations.of(context).following
                    : AppLocalizations.of(context).follow,
                style: TextStyle(
                  color: isFollowing ? Colors.grey : AppColors.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildPostStats(PostModel post, PostController controller) {
    return Obx(() {
      final currentPost =
          widget.controller.allPosts.firstWhereOrNull(
            (p) => p.id == widget.post.id,
          ) ??
          widget.post;

      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: AppHelperFunctions.isDarkMode(Get.context!)
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.grey.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppHelperFunctions.isDarkMode(Get.context!)
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _StatItem(
              icon:
                  currentPost.likedBy.contains(
                    widget.controller.userController.user.value.id,
                  )
                  ? Iconsax.heart5
                  : Iconsax.heart,
              count: currentPost.likeCount,
              isActive: currentPost.likedBy.contains(
                widget.controller.userController.user.value.id,
              ),
              activeColor: Colors.redAccent,
              onTap: () => widget.controller.toggleLike(currentPost.id),
              onLabelTap: () => currentPost.likeCount > 0
                  ? _showLikesBottomSheet(currentPost)
                  : null,
            ),
            _StatItem(
              icon: Iconsax.message,
              count: currentPost.commentCount,
              activeColor: AppColors.primaryColor,
              onTap: () {},
            ),
            _StatItem(
              icon: Iconsax.share,
              count: currentPost.shareCount,
              activeColor: Colors.blue,
              onTap: () => widget.controller.sharePost(currentPost),
            ),
            _StatItem(
              icon:
                  currentPost.savedBy.contains(
                    widget.controller.userController.user.value.id,
                  )
                  ? Iconsax.archive_15
                  : Iconsax.archive_1,
              count: currentPost.savedBy.length,
              isActive: currentPost.savedBy.contains(
                widget.controller.userController.user.value.id,
              ),
              activeColor: AppColors.primaryColor,
              onTap: () => widget.controller.toggleSave(currentPost.id),
            ),
            _StatItem(
              icon: Iconsax.eye,
              count: currentPost.viewCount,
              activeColor: Colors.purple,
              onTap: () => widget.controller.showPostViewers(currentPost),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPostMenu(PostModel post, PostController controller) {
    final localizations = AppLocalizations.of(context);
    return PopupMenuButton(
      icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
      itemBuilder: (context) => [
        if (widget.post.userId ==
            widget.controller.userController.user.value.id) ...[
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.edit, size: 20),
                const SizedBox(width: 12),
                Text(localizations.edit),
              ],
            ),
            onTap: () => Future.delayed(
              Duration.zero,
              () => _showEditPostDialog(widget.post, widget.controller),
            ),
          ),
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.delete, size: 20, color: Colors.red),
                const SizedBox(width: 12),
                Text(
                  localizations.delete,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
            onTap: () => Future.delayed(
              Duration.zero,
              () => _showDeleteConfirmation(widget.post.id, widget.controller),
            ),
          ),
        ] else ...[
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.flag_rounded, size: 20, color: Colors.orange),
                const SizedBox(width: 12),
                Text(txt.reportPost),
                // Text('Report Post'),
              ],
            ),
            onTap: () => Future.delayed(
              Duration.zero,
              () => Get.bottomSheet(
                ReportContentDialog(
                  contentId: widget.post.id,
                  contentType: 'post',
                ),
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
              ),
            ),
          ),
          PopupMenuItem(
            child: Row(
              children: [
                const Icon(Icons.block_rounded, size: 20, color: Colors.red),
                const SizedBox(width: 12),
                Text(localizations.blockUser),
              ],
            ),
            onTap: () async {
              // Close menu first
              Navigator.of(context).pop();
              final userController = UserController.instance;
              if (userController.isAuthenticatedAndProceed(context)) {
                await userController.blockUser(widget.post.userId);
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildCategories(PostModel post) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.lg),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: post.categories
            .map(
              (c) => Chip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildPlaceLink(PostModel post, PostController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.lg),
      child: GestureDetector(
        onTap: () =>
            widget.controller.navigateToMentionedPlace(widget.post.placeId!),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on,
                size: 18,
                color: AppColors.primaryColor,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  widget.post.placeName ??
                      AppLocalizations.of(context).viewPlace,
                  style: const TextStyle(
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLikesBottomSheet(PostModel post) {
    final dark = AppHelperFunctions.isDarkMode(Get.context!);
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 400,
        decoration: BoxDecoration(
          color: dark ? AppColors.dark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              AppLocalizations.of(Get.context!).likedBy,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<UserModel>>(
                future: UserRepository.instance.fetchUsersByIds(post.likedBy),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final users = snapshot.data!;
                  return ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) => ListTile(
                      leading: CircleAvatar(
                        backgroundImage: CachedNetworkImageProvider(
                          users[index].profilePicture,
                        ),
                      ),
                      title: Text(users[index].fullName),
                      subtitle: Text('@${users[index].userName}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditPostDialog(PostModel post, PostController controller) {
    final titleController = TextEditingController(text: post.title);
    final contentController = TextEditingController(text: post.content);
    final dark = AppHelperFunctions.isDarkMode(Get.context!);

    final localizations = AppLocalizations.of(Get.context!);
    Get.dialog(
      AlertDialog(
        backgroundColor: dark ? AppColors.darkerGrey : Colors.white,
        title: Text(localizations.editPost),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: localizations.title),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              decoration: InputDecoration(labelText: localizations.content),
              maxLines: 5,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(localizations.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              widget.controller.updatePost(
                widget.post.id,
                titleController.text,
                contentController.text,
              );
              Get.back();
            },
            child: Text(localizations.save),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String postId, PostController controller) {
    final localizations = AppLocalizations.of(Get.context!);
    Get.dialog(
      AlertDialog(
        title: Text(localizations.deletePost),
        content: Text(localizations.deletePostConfirmation),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () {
              widget.controller.deletePostById(postId);
              Get.back();
            },
            child: Text(
              localizations.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final localizations = AppLocalizations.of(Get.context!);
    final difference = DateTime.now().difference(timestamp);
    if (difference.inSeconds < 60) return localizations.now;
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.count,
    this.isActive = false,
    this.activeColor,
    this.onTap,
    this.onLabelTap,
  });

  final IconData icon;
  final int count;
  final bool isActive;
  final Color? activeColor;
  final VoidCallback? onTap;
  final VoidCallback? onLabelTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Icon(
              icon,
              color: isActive
                  ? (activeColor ?? Colors.red)
                  : Colors.grey.shade600,
              size: 24,
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: onLabelTap,
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: isActive
                      ? (activeColor ?? Colors.red)
                      : Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentItemWidget extends StatelessWidget {
  const _CommentItemWidget({
    required this.comment,
    required this.postId,
    required this.controller,
    this.highlightId,
  });

  final PostCommentModel comment;
  final String postId;
  final PostController controller;
  final String? highlightId;

  @override
  Widget build(BuildContext context) {
    final userId = controller.userController.user.value.id ?? '';
    final txt = AppLocalizations.of(context);

    return Obx(() {
      // Find latest version of comment in case of updates
      final latestComment =
          controller.postComments[postId]?.firstWhereOrNull(
            (c) => c.id == comment.id,
          ) ??
          comment;

      final isLiked = latestComment.likes.contains(userId);
      final isDisliked = latestComment.dislikes.contains(userId);

      return GlowingWrapper(
        isHighlighted: highlightId == latestComment.id,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container for Main Comment Content
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row: Avatar, Name, Time, Menu
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              final creator = CreatorsController
                                  .instance
                                  .allCreators
                                  .firstWhereOrNull(
                                    (u) => u.userName == latestComment.userName,
                                  );
                              if (creator != null) {
                                Get.to(
                                  () => CreatorDetailsScreen(creator: creator),
                                );
                              }
                            },
                            child: CircleAvatar(
                              radius: 16,
                              backgroundImage:
                                  latestComment.userAvatar.isNotEmpty
                                  ? CachedNetworkImageProvider(
                                      latestComment.userAvatar,
                                    )
                                  : null,
                              child: latestComment.userAvatar.isEmpty
                                  ? const Icon(Icons.person, size: 16)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  final creator = CreatorsController
                                      .instance
                                      .allCreators
                                      .firstWhereOrNull(
                                        (u) =>
                                            u.userName ==
                                            latestComment.userName,
                                      );
                                  if (creator != null) {
                                    Get.to(
                                      () => CreatorDetailsScreen(
                                        creator: creator,
                                      ),
                                    );
                                  }
                                },
                                child: Text(
                                  latestComment.userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppHelperFunctions.getFormattedDate(
                                  latestComment.timestamp,
                                ),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // 3-Dot Menu for Owner
                      if (userId == latestComment.userId)
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.more_vert,
                              size: 16,
                              color: Colors.grey,
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                controller.prepareEdit(
                                  latestComment.id,
                                  latestComment.comment,
                                );
                              } else if (value == 'delete') {
                                controller.deleteComment(
                                  postId,
                                  latestComment.id,
                                );
                              }
                            },
                            itemBuilder: (context) => [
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
                                    const Icon(
                                      Icons.delete,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      txt.delete,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Obx(() {
                    final isEditingThis =
                        controller.isEditing.value &&
                        controller.editingCommentId.value == latestComment.id;

                    if (isEditingThis) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(left: 44),
                      child: ReadMoreText(
                        latestComment.comment,
                        trimLines: 3,
                        trimMode: TrimMode.Line,
                        trimCollapsedText: txt.showMore,
                        trimExpandedText: txt.showLess,
                        style: const TextStyle(fontSize: 14),
                        moreStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                        lessStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 8),

                  // Action Bar
                  Padding(
                    padding: const EdgeInsets.only(left: 44),
                    child: Row(
                      children: [
                        // Like
                        GestureDetector(
                          onTap: () => controller.toggleCommentLike(
                            postId,
                            latestComment.id,
                            userId,
                            latestComment,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isLiked ? Iconsax.like_15 : Iconsax.like_1,
                                size: 16,
                                color: isLiked
                                    ? Colors.black
                                    : Colors.grey[700],
                              ),
                              if (latestComment.likes.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '${latestComment.likes.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Dislike
                        GestureDetector(
                          onTap: () => controller.toggleCommentDislike(
                            postId,

                            latestComment.id,
                            userId,
                          ),
                          child: Icon(
                            isDisliked ? Iconsax.dislike5 : Iconsax.dislike,
                            size: 16,
                            color: isDisliked ? Colors.black : Colors.grey[700],
                          ),
                        ),

                        const SizedBox(width: 24),

                        // Reply Button
                        GestureDetector(
                          onTap: () => controller.prepareReply(
                            latestComment.id,
                            latestComment.userName,
                            latestComment.id,
                          ),
                          child: Text(
                            txt.reply,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Replies Section
            Builder(
              builder: (context) {
                // Access replyReplies reactively (inside Obx)
                final directReplies =
                    controller.replyReplies[latestComment.id] ?? [];

                if (directReplies.isEmpty) return const SizedBox.shrink();

                // Sort by timestamp
                final sortedReplies = List<ReplyModel>.from(directReplies);
                sortedReplies.sort(
                  (a, b) => a.timestamp.compareTo(b.timestamp),
                );

                return Padding(
                  padding: const EdgeInsets.only(left: 44),
                  child: Column(
                    children: sortedReplies
                        .map(
                          (reply) => RecursiveCommentWidget(
                            reply: reply,
                            postId: postId,
                            rootCommentId: latestComment.id,
                            parentId: latestComment.id,
                            highlightCommentId: highlightId,
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }
}

// Obsolete _showEditCommentDialog removed

class _CommentInputField extends StatelessWidget {
  const _CommentInputField({required this.postId, required this.controller});
  final String postId;
  final PostController controller;

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: dark ? AppColors.dark : Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(
            () => controller.isEditing.value
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit,
                          size: 16,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context).editYourComment,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => controller.cancelEdit(),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(),
          ),
          Obx(() {
            if (controller.replyingToCommentId.isEmpty) return const SizedBox();
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.reply,
                    size: 16,
                    color: AppColors.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${AppLocalizations.of(context).replyingTo} '
                    '${controller.replyingToUserName.value}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => controller.cancelReply(),
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              /// -- Current User Avatar
              Obx(() {
                final user = controller.userController.user.value;
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primaryColor,
                    backgroundImage: user.profilePicture.isNotEmpty
                        ? CachedNetworkImageProvider(user.profilePicture)
                        : null,
                    child: user.profilePicture.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 20,
                            color: Colors.white,
                          )
                        : null,
                  ),
                );
              }),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: dark ? AppColors.darkerGrey : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: TextField(
                    controller: controller.commentController,
                    maxLines: 4,
                    minLines: 1,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context).addAComment,
                      border: InputBorder.none,
                      hintStyle: const TextStyle(fontSize: 14),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Obx(
                () => Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: controller.isLoading.value
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            controller.isEditing.value
                                ? Icons.check_rounded
                                : Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                    onPressed: () {
                      final text = controller.commentController.text.trim();
                      if (text.isEmpty || controller.isLoading.value) return;

                      if (controller.isEditing.value) {
                        if (controller.editingReplyId.value.isNotEmpty) {
                          controller
                              .updateReply(
                                postId,
                                controller.activeRootCommentId.value,
                                controller.editingParentId.value,
                                controller.editingReplyId.value,
                                text,
                              )
                              .then((_) => controller.cancelEdit());
                        } else {
                          controller
                              .updateComment(
                                postId,
                                controller.editingCommentId.value,
                                text,
                              )
                              .then((_) => controller.cancelEdit());
                        }
                      } else if (controller.replyingToCommentId.isEmpty) {
                        controller.addComment(postId);
                      } else {
                        controller.addReply(
                          postId,
                          controller.replyingToCommentId.value,
                          rootCommentId: controller.activeRootCommentId.value,
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
