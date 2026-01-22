import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/features/review/models/reply_model.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/common/widgets/effects/glowing_wrapper.dart';

class RecursiveCommentWidget extends StatelessWidget {
  final ReplyModel reply;
  final int depth;
  final String postId;
  final String rootCommentId;
  final String parentId; // Added for correct targeting in PostController
  final String? highlightCommentId;

  const RecursiveCommentWidget({
    super.key,
    required this.reply,
    required this.postId,
    required this.rootCommentId,
    required this.parentId, // Required now
    this.depth = 0,
    this.highlightCommentId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = PostController.instance;
    final txt = AppLocalizations.of(context);
    final userId = controller.userController.user.value.id;

    return Obx(() {
      // 1. Get the latest replies for the SPECIFIC parent of this widget
      final latestReplies = controller.replyReplies[parentId] ?? [];

      // 2. Identify the current version of this reply for latest stats
      final currentReply = latestReplies.firstWhere(
        (r) => r.id == reply.id,
        orElse: () => reply,
      );

      // 3. Get any nested replies for this current reply
      final children = controller.getNestedReplies(currentReply.id);
      children.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final isLiked = currentReply.likes.contains(userId);
      final isDisliked = currentReply.dislikes.contains(userId);

      return GlowingWrapper(
        isHighlighted: highlightCommentId == currentReply.id,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The Reply Itself
            Container(
              padding: EdgeInsets.only(
                left: (depth > 0) ? 12.0 : 0,
                top: 8,
                bottom: 8,
              ),
              decoration: BoxDecoration(
                border: depth > 0
                    ? Border(
                        left: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      )
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header (User info + Menu)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundImage: currentReply.userAvatar.isNotEmpty
                                ? CachedNetworkImageProvider(
                                    currentReply.userAvatar,
                                  )
                                : null,
                            child: currentReply.userAvatar.isEmpty
                                ? const Icon(Icons.person, size: 12)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            currentReply.userName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            txt.formatTimeAgo(currentReply.timestamp),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),

                      if (userId == currentReply.userId)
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
                                  currentReply.id,
                                  currentReply.replyText,
                                  isReply: true,
                                  parentId: parentId,
                                );
                              } else if (value == 'delete') {
                                controller.deleteReply(
                                  postId,
                                  rootCommentId,
                                  parentId,
                                  currentReply.id,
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

                  const SizedBox(height: 4),

                  Padding(
                    padding: const EdgeInsets.only(left: 32),
                    child: Obx(() {
                      final isEditingThis =
                          controller.isEditing.value &&
                          controller.editingReplyId.value == currentReply.id;
                      if (isEditingThis) return const SizedBox.shrink();
                      return Text(
                        currentReply.replyText,
                        style: const TextStyle(fontSize: 14),
                      );
                    }),
                  ),

                  const SizedBox(height: 8),

                  // Action Bar (Like, Dislike, Reply)
                  Padding(
                    padding: const EdgeInsets.only(left: 32),
                    child: Row(
                      children: [
                        // Like
                        GestureDetector(
                          onTap: () => controller.toggleReplyLike(
                            postId,
                            rootCommentId,
                            parentId,
                            currentReply.id,
                            userId ?? '',
                            currentReply,
                          ),
                          child: Icon(
                            isLiked ? Iconsax.like_15 : Iconsax.like_1,
                            size: 16,
                            color: isLiked ? Colors.black : Colors.grey[700],
                          ),
                        ),
                        if (currentReply.likes.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Text(
                            currentReply.likes.length.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],

                        const SizedBox(width: 16),

                        // Dislike
                        GestureDetector(
                          onTap: () => controller.toggleReplyDislike(
                            postId,
                            rootCommentId,
                            parentId,
                            currentReply.id,
                            userId ?? '',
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
                          onTap: () {
                            controller.prepareReply(
                              currentReply.id,
                              currentReply.userName,
                              rootCommentId,
                            );
                          },
                          child: Text(
                            txt.reply,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Recursive Children
            if (children.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Column(
                  children: children
                      .map(
                        (child) => RecursiveCommentWidget(
                          reply: child,
                          postId: postId,
                          rootCommentId: rootCommentId,
                          parentId: currentReply
                              .id, // Current reply is the parent of these children
                          depth: depth + 1,
                          highlightCommentId: highlightCommentId,
                        ),
                      )
                      .toList(),
                ),
              ),
          ],
        ),
      );
    });
  }

  // Removed _showEditDialog as it's now handled by controller
}
