// widgets/comment_widget.dart - Updated for nested replies
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:readmore/readmore.dart';
import 'package:reviews_app/common/widgets/place/rating/rating_indicator.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../controllers/comment_controller.dart';
import '../../../models/comment_model.dart';
import 'package:reviews_app/common/widgets/effects/glowing_wrapper.dart';
import '../../creator/creator_details.dart';

class CommentCard extends StatelessWidget {
  final CommentModel comment;
  final bool isReply;
  final double? rating;
  final int nestLevel;
  final String? highlightCommentId;

  const CommentCard({
    super.key,
    required this.comment,
    this.isReply = false,
    this.rating,
    this.nestLevel = 0,
    this.highlightCommentId,
  });

  @override
  Widget build(BuildContext context) {
    final CommentController commentController = Get.find<CommentController>();
    final String currentUserId = commentController.authRepo.getUserID;
    final bool isOwner = comment.userId == currentUserId;

    // NEW: Calculate left margin based on nest level (max 3 levels deep)
    final double leftMargin = (nestLevel * 16.0).clamp(0.0, 48.0);
    final textTheme = Theme.of(context).textTheme;
    final txt = AppLocalizations.of(context);

    return GlowingWrapper(
      isHighlighted: highlightCommentId == comment.id,
      child: Container(
        margin: EdgeInsets.only(left: leftMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// User Profile, Name, and Options
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () async {
                    final creator = await UserRepository.instance.fetchUserById(
                      comment.userId,
                    );
                    final tag =
                        'comment_avatar_${comment.userId}_${comment.id}';
                    Get.to(
                      () =>
                          CreatorDetailsScreen(creator: creator, heroTag: tag),
                    );
                  },
                  child: Row(
                    children: [
                      Hero(
                        tag: 'comment_avatar_${comment.userId}_${comment.id}',
                        child: CircleAvatar(
                          backgroundColor: AppColors.primaryColor,
                          backgroundImage: comment.userAvatar.isNotEmpty
                              ? CachedNetworkImageProvider(comment.userAvatar)
                              : null,
                          child: comment.userAvatar.isEmpty
                              ? const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceBtwItems),
                      Text(comment.userName, style: textTheme.titleLarge),
                    ],
                  ),
                ),
                if (isOwner)
                  _buildOwnerMenu(
                    context,
                    commentController,
                    comment.id,
                    comment.commentText,
                  )
                else
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            /// Rating and Date (Hidden for nested replies)
            if (!isReply && rating != null)
              Row(
                children: [
                  AppRatingBarIndicator(rating: rating!),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Text(
                    _formatTime(context, comment.timestamp),
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            if (!isReply && rating != null)
              const SizedBox(height: AppSizes.spaceBtwItems),

            /// Comment Text
            Obx(() {
              final isCurrentEditing =
                  commentController.isEditing.value &&
                  commentController.editingCommentId.value == comment.id;

              if (isCurrentEditing) {
                return const SizedBox.shrink();
              }

              return ReadMoreText(
                comment.commentText,
                trimLines: 2,
                trimExpandedText: txt.showLess,
                trimCollapsedText: txt.showMore,
                trimMode: TrimMode.Line,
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
              );
            }),
            const SizedBox(height: AppSizes.spaceBtwItems),

            /// Actions: Like, Dislike, and Reply
            Padding(
              padding: const EdgeInsets.only(left: AppSizes.sm),
              child: Obx(() {
                final userReaction = commentController.getCommentReaction(
                  comment.id,
                );

                return Row(
                  children: [
                    /// Like Button
                    TextButton.icon(
                      onPressed: () =>
                          commentController.likeComment(comment.id, true),
                      icon: Icon(
                        Icons.thumb_up_alt_outlined,
                        size: 18,
                        color: userReaction['liked'] == true
                            ? AppColors.primaryColor
                            : AppColors.grey,
                      ),
                      label: Text(
                        comment.likes.length.toString(),
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceBtwItems),

                    /// Dislike Button
                    TextButton.icon(
                      onPressed: () =>
                          commentController.likeComment(comment.id, false),
                      icon: Icon(
                        Icons.thumb_down_alt_outlined,
                        size: 18,
                        color: userReaction['disliked'] == true
                            ? AppColors.primaryColor
                            : AppColors.grey,
                      ),
                      label: Text(
                        comment.dislikes.length.toString(),
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceBtwItems),

                    /// Reply Button - Show for all comments (including replies to replies)
                    TextButton.icon(
                      onPressed: () => commentController.prepareReply(
                        comment.id,
                        comment.userName,
                      ),
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        size: 18,
                        color: AppColors.darkGrey,
                      ),
                      label: Obx(() {
                        final totalReplies = commentController
                            .getTotalReplyCount(comment.id);
                        return Text(
                          totalReplies.toString(),
                          style: textTheme.bodyMedium,
                        );
                      }),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    ),
                  ],
                );
              }),
            ),

            /// Show Replies Section - Show for any comment that has replies
            Obx(() {
              final hasReplies = commentController.hasReplies(comment.id);
              final showReplies =
                  commentController.showRepliesMap[comment.id] ?? false;
              final nestedReplies = commentController.getNestedReplies(
                comment.id,
              );

              if (hasReplies) {
                return Column(
                  children: [
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    /// Show/Hide Replies Button
                    GestureDetector(
                      onTap: () =>
                          commentController.toggleShowReplies(comment.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              showReplies
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              size: 16,
                              color: AppColors.darkGrey,
                            ),
                            const SizedBox(width: 4),
                            Obx(() {
                              final totalReplies = commentController
                                  .getTotalReplyCount(comment.id);
                              return Text(
                                '${showReplies ? txt.hide : txt.show} $totalReplies ${totalReplies == 1 ? txt.reply : txt.replies}',
                                style: textTheme.bodyMedium!.copyWith(
                                  color: AppColors.darkGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                    /// Nested Replies List
                    if (showReplies && nestedReplies.isNotEmpty)
                      Column(
                        children: [
                          const SizedBox(height: AppSizes.spaceBtwItems),
                          Column(
                            children: nestedReplies
                                .map(
                                  (reply) => CommentCard(
                                    comment: reply,
                                    isReply: true,
                                    nestLevel: nestLevel + 1,
                                    highlightCommentId: highlightCommentId,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                  ],
                );
              } else {
                return const SizedBox.shrink();
              }
            }),

            const SizedBox(height: AppSizes.spaceBtwSections),
          ],
        ),
      ),
    );
  }

  Widget _buildOwnerMenu(
    BuildContext context,
    CommentController controller,
    String commentId,
    String currentText,
  ) {
    final appLocalizations = AppLocalizations.of(context);

    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'edit':
            controller.prepareEdit(
              commentId,
              currentText,
              parentId: comment.parentCommentId,
            );
            break;
          case 'delete':
            _showDeleteDialog(context, controller, commentId);
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: 'edit', child: Text(appLocalizations.edit)),
        PopupMenuItem(value: 'delete', child: Text(appLocalizations.delete)),
      ],
    );
  }

  // Removed _showEditDialog, _showDeleteDialog, _showReplyDialog as they are now handled by controller or simpler alerts
  void _showDeleteDialog(
    BuildContext context,
    CommentController controller,
    String commentId,
  ) {
    // We keep delete dialog as it's a confirmation
    final appLocalizations = AppLocalizations.of(context);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(appLocalizations.deleteComment),
          content: Text(appLocalizations.deleteCommentConfirmation),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(appLocalizations.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.deleteComment(commentId);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(appLocalizations.delete),
            ),
          ],
        );
      },
    );
  }

  // --- Removed obsolete dialogs ---

  String _formatTime(BuildContext context, DateTime dateTime) {
    return AppLocalizations.of(context).formatTimeAgo(dateTime);
  }
}
