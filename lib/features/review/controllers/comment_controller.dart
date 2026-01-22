import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Add this
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import '../../../data/repositories/comment/comment_repository.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/popups/loaders.dart';
import '../../personalization/controllers/user_controller.dart';
import '../models/comment_model.dart';
import '../models/place_model.dart';
import 'package:reviews_app/data/services/notifications/notification_service.dart';
import '../../../data/repositories/authentication/authentication_repository.dart';
import '../../../data/repositories/place/place_repository.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';
import '../../../utils/logging/logger.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';

class CommentController extends GetxController {
  static CommentController get instance => Get.find();

  final _commentRepository = Get.put(CommentRepository());
  final authRepo = AuthenticationRepository.instance;
  final notificationController = NotificationController.instance;

  // Reactive state
  final RxList<CommentModel> _comments = <CommentModel>[].obs;
  final RxMap<String, List<CommentModel>> _replies =
      <String, List<CommentModel>>{}.obs;
  final RxMap<String, Map<String, bool>> _commentReactions =
      <String, Map<String, bool>>{}.obs;
  final RxMap<String, bool> _showRepliesMap = <String, bool>{}.obs;
  final RxBool _isLoading = false.obs;
  final RxString _currentPlaceId = ''.obs;

  // Pagination Variables
  final RxBool isFetchingComments = false.obs;
  final RxBool isLoadingMoreComments = false.obs;
  final RxBool hasMoreComments = true.obs;
  DocumentSnapshot? _lastCommentDoc;
  StreamSubscription<List<CommentModel>>? _commentsSubscription;
  StreamSubscription<PlaceModel>? _placeSubscription;
  final Rx<PlaceModel?> place = Rxn<PlaceModel>();
  final TextEditingController commentController = TextEditingController();

  // Editing State
  final RxString editingCommentId = ''.obs;
  final RxString editingParentId = ''.obs;
  final RxBool isEditing = false.obs;
  final RxString editingInitialText = ''.obs;
  final RxString replyingToCommentId = ''.obs;
  final RxString replyingToUserName = ''.obs;
  final RxBool isReplying = false.obs;

  // Getters
  List<CommentModel> get comments => _comments;
  bool get isLoading => _isLoading.value;
  String get currentPlaceId => _currentPlaceId.value;
  Map<String, bool> get showRepliesMap => _showRepliesMap;

  List<CommentModel> getRepliesForComment(String commentId) =>
      _replies[commentId] ?? [];

  Map<String, bool> getCommentReaction(String commentId) =>
      _commentReactions[commentId] ?? {'liked': false, 'disliked': false};

  // NEW: Get nested replies for any comment (supports unlimited nesting)
  List<CommentModel> getNestedReplies(String commentId) {
    return _replies[commentId] ?? [];
  }

  // Check if a comment has any replies
  bool hasReplies(String commentId) {
    return _replies.containsKey(commentId) && _replies[commentId]!.isNotEmpty;
  }

  // NEW: Get the total nested reply count for a comment (including nested replies)
  int getTotalReplyCount(String commentId) {
    final directReplies = _replies[commentId] ?? [];
    int totalCount = directReplies.length;

    // Recursively count nested replies
    for (final reply in directReplies) {
      totalCount += getTotalReplyCount(reply.id);
    }

    return totalCount;
  }

  // Toggle show/hide replies for a comment
  void toggleShowReplies(String commentId) {
    final currentState = _showRepliesMap[commentId] ?? false;
    _showRepliesMap[commentId] = !currentState;
  }

  // --- Prepare for Edit ---
  void prepareEdit(String commentId, String currentText, {String? parentId}) {
    // Cancel reply if editing
    cancelReply();

    editingCommentId.value = commentId;
    editingParentId.value = parentId ?? '';
    editingInitialText.value = currentText;
    commentController.text = currentText;
    isEditing.value = true;
  }

  void cancelEdit() {
    editingCommentId.value = '';
    editingParentId.value = '';
    editingInitialText.value = '';
    commentController.clear();
    isEditing.value = false;
  }

  // --- Prepare for Reply ---
  void prepareReply(String commentId, String userName) {
    // Cancel edit if replying
    cancelEdit();

    replyingToCommentId.value = commentId;
    replyingToUserName.value = userName;
    isReplying.value = true;
  }

  void cancelReply() {
    replyingToCommentId.value = '';
    replyingToUserName.value = '';
    isReplying.value = false;
  }

  // Initialize comments for a place
  void initializeComments(PlaceModel placeData) {
    _currentPlaceId.value = placeData.id;
    place.value = placeData; // Set initial data
    streamPlaceComments(placeData.id);
  }

  /// Fetch initial comments (Page 1)
  Future<void> fetchComments() async {
    try {
      isFetchingComments.value = true;
      hasMoreComments.value = true;
      _lastCommentDoc = null;
      _comments.clear();

      final result = await _commentRepository.fetchCommentsPaginated(
        placeId: _currentPlaceId.value,
        limit: 15,
      );

      _comments.assignAll(result.comments);
      _lastCommentDoc = result.lastDoc;

      if (result.comments.length < 15) {
        hasMoreComments.value = false;
      }

      // Load reactions and replies for loaded comments
      _processLoadedComments(result.comments);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: txt.errorLoading);
    } finally {
      isFetchingComments.value = false;
    }
  }

  /// Load More Comments (Pagination)
  Future<void> loadMoreComments() async {
    if (isLoadingMoreComments.value || !hasMoreComments.value) return;

    try {
      isLoadingMoreComments.value = true;

      final result = await _commentRepository.fetchCommentsPaginated(
        placeId: _currentPlaceId.value,
        limit: 15,
        startAfter: _lastCommentDoc,
      );

      final newComments = result.comments;
      _lastCommentDoc = result.lastDoc;

      if (newComments.isEmpty) {
        hasMoreComments.value = false;
      } else {
        _comments.addAll(newComments);
        if (newComments.length < 15) {
          hasMoreComments.value = false;
        }
        // Load reactions and replies for new comments
        _processLoadedComments(newComments);
      }
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: txt.errorLoading);
    } finally {
      isLoadingMoreComments.value = false;
    }
  }

  void _processLoadedComments(List<CommentModel> comments) {
    for (final comment in comments) {
      _loadUserReaction(comment.id);
      _loadReplies(comment.id);
    }
  }

  void _loadReplies(String commentId) {
    _commentRepository.getRepliesForComment(commentId).listen((replies) {
      _replies[commentId] = replies;

      // Load user reactions for replies
      for (final reply in replies) {
        _loadUserReaction(reply.id);
        // NEW: Load nested replies recursively
        _loadReplies(reply.id);
      }
    });
  }

  Future<void> _loadUserReaction(String commentId) async {
    try {
      final userId = authRepo.getUserID;
      if (userId.isEmpty) return;

      final reaction = await _commentRepository.getUserCommentReaction(
        commentId,
        userId,
      );
      _commentReactions[commentId] = reaction;
    } catch (e) {
      AppLoaders.errorSnackBar(
        // title: 'Oh Snap!',
        title: txt.ohSnap,
        // message: 'Error loading user reaction: $e',
        message: txt.errorLoading,
      );
    }
  }

  // Add comment with proper nested reply handling
  // Future<void> addComment(String commentText, {String? parentCommentId}) async {
  //   try {
  //     _isLoading.value = true;

  //     final userId = authRepo.getUserID;

  //     if (userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
  //       AppLoaders.warningSnackBar(
  //         // title: 'Authentication Required',
  //         title: txt.authenticationRequired,
  //         // message: 'Please sign in or create an account to comment.',
  //         message: txt.pleaseLogInToUseFeature,
  //       );
  //       Get.to(() => const SignupScreen());
  //       return;
  //     }

  //     final userName = UserController.instance.user.value.fullName;
  //     final userAvatar = UserController.instance.user.value.profilePicture;

  //     final comment = CommentModel(
  //       id: DateTime.now().millisecondsSinceEpoch.toString(),
  //       placeId: _currentPlaceId.value,
  //       userId: userId,
  //       userName: userName,
  //       userAvatar: userAvatar,
  //       commentText: commentText,
  //       timestamp: DateTime.now(),
  //       updatedAt: DateTime.now(),
  //       parentCommentId: parentCommentId,
  //     );

  //     await _commentRepository.addComment(comment);

  //     // If it's a reply, update ALL parent comment reply counts recursively
  //     if (parentCommentId != null) {
  //       await _updateParentReplyCounts(parentCommentId, 1);
  //     }

  //     // --- NOTIFICATIONS ---
  //     // Get Place details first to get owner ID and name
  //     try {
  //       debugPrint('TRY IS Executed');
  //       final placeRepository =
  //           Get.find<
  //             PlaceRepository
  //           >(); // Assuming PlaceRepository is registered
  //       // Careful: We want to avoid circular dependencies if possible, but PlaceRepository is usually available.
  //       // Or we can use `Get.find<PlaceController>().placeRepository` if PlaceController is safe to access.
  //       // Assuming PlaceController is initialized since we are viewing a place.
  //       final place = await placeRepository.getPlaceById(_currentPlaceId.value);

  //       // if (place != null) {
  //       if (parentCommentId == null) {
  //         // Case 1: New Comment on Place -> Notify Place Owner
  //         if (place!.userId != userId) {
  //           await NotificationService.sendPlaceCommentNotification(
  //             placeOwnerId: place.userId,
  //             placeId: place.id,
  //             placeName: place.title,
  //             commentId: comment.id,
  //             commentText: comment.commentText,
  //           );
  //         }
  //       } else {
  //         // Case 2: Reply to Comment -> Notify Parent Comment Author
  //         final parentComment = _getCommentById(parentCommentId);
  //         if (parentComment != null && parentComment.userId != userId) {
  //           await NotificationService.sendCommentReplyNotification(
  //             parentCommentAuthorId: parentComment.userId,
  //             replierId: userId,
  //             replierName: userName,
  //             replierAvatar: userAvatar,
  //             commentId: comment.id,
  //             parentCommentId: parentCommentId,
  //             placeId: place!.id,
  //             replyText: comment.commentText,
  //           );
  //         }
  //         // }
  //       }
  //     } catch (nm) {
  //       debugPrint('Error sending comment notification: $nm');
  //     }
  //     // ---------------------

  //     _isLoading.value = false;
  //     AppLoaders.successSnackBar(
  //       // title: 'Success',
  //       title: txt.success,
  //       // message: 'Comment added successfully',
  //       message: txt.commentAddedSuccessfully,
  //       // message: txt
  //     );
  //   } catch (e) {
  //     _isLoading.value = false;
  //     AppLoaders.errorSnackBar(
  //       // title: 'Oh Snap!',
  //       title: txt.ohSnap,
  //       // message: 'Failed to add comment: $e',
  //       message: txt.failedToAddComment,
  //     );
  //   }
  // }

  Future<bool> addComment(String commentText, {String? parentCommentId}) async {
    final userId = authRepo.getUserID;

    if (userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
      AppGuestInterceptor.showSignInPrompt();
      return false;
    }

    final userName = UserController.instance.user.value.fullName;
    final userAvatar = UserController.instance.user.value.profilePicture;

    final comment = CommentModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      placeId: _currentPlaceId.value,
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      commentText: commentText,
      timestamp: DateTime.now(),
      updatedAt: DateTime.now(),
      parentCommentId: parentCommentId,
    );

    // 0. Optimistic Update: Add to local state immediately
    if (parentCommentId == null) {
      _comments.insert(0, comment);
    } else {
      if (!_replies.containsKey(parentCommentId)) {
        _replies[parentCommentId] = <CommentModel>[];
      }
      _replies[parentCommentId]!.insert(0, comment);
      // Force update map
      _replies.refresh();
    }

    try {
      _isLoading.value = true;

      // 1. Persist to Firestore
      await _commentRepository.addComment(comment);

      // If it's a reply, update ALL parent comment reply counts recursively
      if (parentCommentId != null) {
        await _updateParentReplyCounts(parentCommentId, 1);
      }

      // 2. Unlock UI immediately after persistence
      _isLoading.value = false;
      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.commentAddedSuccessfully,
      );

      // 3. Send Notifications & Logs (Background-like)
      _sendNotificationsAndLogs(comment, commentText, parentCommentId, txt);

      return true;
    } catch (e) {
      // Revert Optimistic Update on failure
      _removeCommentFromState(comment.id, parentCommentId);

      _isLoading.value = false;
      AppLoaders.errorSnackBar(
        title: txt.ohSnap,
        message: txt.failedToAddComment,
      );
      return false;
    } finally {
      // Double safety to ensure loading never sticks
      if (_isLoading.value) _isLoading.value = false;
    }
  }

  // Extracted Notification Logic to keep addComment clean and non-blocking
  Future<void> _sendNotificationsAndLogs(
    CommentModel comment,
    String commentText,
    String? parentCommentId,
    AppLocalizations txt,
  ) async {
    try {
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: parentCommentId == null
            ? txt.logAddedCommentToPlace
            : txt.logRepliedToComment,
        targetId: _currentPlaceId.value,
        targetType: 'Place',
        metadata: {
          'comment': commentText,
          'isReply': parentCommentId != null,
          'parentId': parentCommentId,
        },
      );

      final placeRepository = Get.find<PlaceRepository>();
      final place = await placeRepository.getPlaceById(_currentPlaceId.value);

      if (place == null) return;

      if (parentCommentId == null) {
        // Case 1: New Comment on Place -> Notify Place Owner
        await NotificationService.sendPlaceCommentNotification(
          placeOwnerId: place.userId,
          placeId: place.id,
          placeName: place.title,
          commentId: comment.id,
          commentText: comment.commentText,
        );
      } else {
        // Case 2: Reply to Comment -> Notify Parent Comment Author
        final parentComment = await _commentRepository.getCommentById(
          parentCommentId,
        );

        if (parentComment != null) {
          final currentUser = UserController.instance.user.value;
          await NotificationService.sendCommentReplyNotification(
            parentCommentAuthorId: parentComment.userId,
            replierId:
                currentUser.id ?? AuthenticationRepository.instance.getUserID,
            replierName: currentUser.fullName,
            replierAvatar: currentUser.profilePicture,
            commentId: comment.id,
            parentCommentId: parentCommentId,
            placeId: place.id,
            replyText: comment.commentText,
          );
        }
      }
    } catch (e) {
      debugPrint('Warning: Error executing post-comment background tasks: $e');
    }
  }

  // Recursively update parent comment reply counts
  Future<void> _updateParentReplyCounts(String commentId, int change) async {
    String currentCommentId = commentId;

    while (currentCommentId.isNotEmpty) {
      await _commentRepository.updateReplyCount(currentCommentId, change);

      // Get the parent of current comment to continue up the chain
      final currentComment = _getCommentById(currentCommentId);
      if (currentComment?.parentCommentId != null) {
        currentCommentId = currentComment!.parentCommentId!;
      } else {
        break; // Reached top-level comment
      }
    }
  }

  // Update comment
  Future<void> updateComment(String commentId, String newText) async {
    try {
      final comment = _getCommentById(commentId);
      if (comment != null) {
        final updatedComment = comment.copyWith(
          commentText: newText,
          updatedAt: DateTime.now(),
        );
        await _commentRepository.updateComment(updatedComment);
        // AppLoaders.successSnackBar(
        //   // title: 'Success',
        //   title: txt.success,
        //   message: 'Comment updated successfully',
        // );
        AppLoaders.successSnackBar(
          title: txt.success,
          message: txt.commentUpdatedSuccess,
        );

        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logUpdatedComment,
          targetId: _currentPlaceId.value,
          targetType: 'Place',
          metadata: {'newText': newText},
        );
      }
    } catch (e) {
      // AppLoaders.errorSnackBar(
      //   title: 'Oh Snap!',
      //   message: 'Failed to update comment: $e',
      // );
      AppLoaders.errorSnackBar(
        title: txt.commentUpdateError,
        message: txt.failedToUpdateComment(e.toString()),
      );
    }
  }

  // UPDATED: Delete comment with proper nested reply handling
  Future<void> deleteComment(String commentId) async {
    try {
      final comment = _getCommentById(commentId);
      if (comment != null) {
        // Get the total number of nested replies to delete (for count update)
        final totalRepliesToDelete = _countAllNestedReplies(commentId) + 1;

        // Delete all nested replies recursively
        await _deleteNestedReplies(commentId);

        // If it's a reply, update ALL parent comment reply counts recursively
        if (comment.parentCommentId != null) {
          await _updateParentReplyCounts(
            comment.parentCommentId!,
            -totalRepliesToDelete,
          );
        }

        await _commentRepository.deleteComment(commentId);

        // Remove from local state
        _removeCommentFromState(commentId, comment.parentCommentId);

        // AppLoaders.successSnackBar(
        //   title: 'Success',
        //   message: 'Comment deleted successfully',
        // );
        AppLoaders.successSnackBar(
          title: txt.success,
          message: txt.commentDeletedSuccess,
        );

        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logDeletedComment,
          targetId: _currentPlaceId.value,
          targetType: 'Place',
        );
      }
    } catch (e) {
      // AppLoaders.errorSnackBar(
      //   title: 'Oh Snap!',
      //   message: 'Failed to delete comment: $e',
      // );
      AppLoaders.errorSnackBar(
        title: txt.commentDeleteError,
        message: txt.failedToDeleteComment(e.toString()),
      );
    }
  }

  // Count all nested replies recursively
  int _countAllNestedReplies(String commentId) {
    int count = 0;
    final directReplies = _replies[commentId] ?? [];

    for (final reply in directReplies) {
      count += 1 + _countAllNestedReplies(reply.id);
    }

    return count;
  }

  // NEW: Delete all nested replies recursively
  Future<void> _deleteNestedReplies(String commentId) async {
    final replies = _replies[commentId] ?? [];

    for (final reply in replies) {
      // Recursively delete nested replies
      await _deleteNestedReplies(reply.id);
      await _commentRepository.deleteComment(reply.id);
    }

    // Clear the replies from local state
    _replies.remove(commentId);
  }

  // NEW: Remove comment from local state properly
  void _removeCommentFromState(String commentId, String? parentCommentId) {
    if (parentCommentId != null) {
      // Remove from parent's replies
      _replies[parentCommentId]?.removeWhere((c) => c.id == commentId);
    } else {
      // Remove from main comments
      _comments.removeWhere((c) => c.id == commentId);
    }

    // Remove from show replies map
    _showRepliesMap.remove(commentId);
    // Remove from reactions
    _commentReactions.remove(commentId);
  }

  // Like/Dislike comment
  Future<void> reactToComment(String commentId, bool isLike) async {
    try {
      final userId = authRepo.getUserID;

      if (userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
        AppGuestInterceptor.showSignInPrompt();
        return;
      }

      await _commentRepository.likeComment(commentId, userId, isLike);
      _loadUserReaction(commentId); // Reload reaction

      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: isLike ? txt.logLikedComment : txt.logDislikedComment,
        targetId: commentId,
        targetType: 'Comment',
      );

      // Send notification if Liked (not dissliked or un-liked)
      // Note: Typically reaction logic is complex (like vs dislike vs unlike).
      // Assuming 'isLike' true means adding a LIKE.
      // If your repo handles toggling, we need to be careful.
      // Assuming 'isLike' param here means "User performed a LIKE action".
      if (isLike) {
        try {
          final comment = _getCommentById(commentId);
          // if (comment != null && comment.userId != userId) {
          if (comment != null) {
            await NotificationService.sendCommentLikedNotification(
              commentAuthorId: comment.userId,
              placeId: _currentPlaceId.value, // We have this in the controller
              commentId: commentId,
              commentText: comment.commentText,
            );
          }
        } catch (nm) {
          debugPrint('Error sending comment like notification: $nm');
        }
      }
    } catch (e) {
      // AppLoaders.errorSnackBar(
      //   title: 'Oh Snap!',
      //   message: 'Failed to react to comment: $e',
      // );
      AppLoaders.errorSnackBar(
        title: txt.commentReactError,
        message: txt.failedToReact(e.toString()),
      );
    }
  }

  // Alias method for consistency
  Future<void> likeComment(String commentId, bool isLike) async {
    await reactToComment(commentId, isLike);
  }

  // Separate method for liking replies if needed
  Future<void> likeReply(String commentId, String replyId, bool isLike) async {
    try {
      final userId = authRepo.getUserID;
      if (userId.isEmpty) {
        // AppLoaders.errorSnackBar(
        //   title: 'Oh Snap!',
        //   message: 'You must be logged in to react',
        // );
        AppLoaders.errorSnackBar(
          title: txt.commentReactError,
          message: txt.youMustBeLoggedIn,
        );
        return;
      }

      // Use the same likeComment method since replies are also comments
      await _commentRepository.likeComment(replyId, userId, isLike);
      _loadUserReaction(replyId); // Reload reaction for this specific reply
    } catch (e) {
      // AppLoaders.errorSnackBar(
      //   title: 'Oh Snap!',
      //   message: 'Failed to react to reply: $e',
      // );
      AppLoaders.errorSnackBar(
        title: txt.commentReactError,
        message: txt.failedToReactToReply(e.toString()),
      );
    }
  }

  /// -- Stream Place Comments (Real-time)
  void streamPlaceComments(String placeId) {
    try {
      _commentsSubscription?.cancel();
      isFetchingComments.value = true;

      _commentsSubscription = _commentRepository
          .getCommentsStream(placeId)
          .listen((comments) {
            if (_comments.isEmpty || _lastCommentDoc == null) {
              _comments.assignAll(comments);
              if (comments.length < 15) {
                hasMoreComments.value = false;
              }
              // Load reactions and replies
              _processLoadedComments(comments);
            } else {
              // Merge updates
              for (var newComment in comments) {
                final index = _comments.indexWhere(
                  (c) => c.id == newComment.id,
                );
                if (index != -1) {
                  _comments[index] = newComment;
                } else {
                  _comments.insert(0, newComment);
                  // Process new comment
                  _loadUserReaction(newComment.id);
                  _loadReplies(newComment.id);
                }
              }
            }
            isFetchingComments.value = false;
          });

      // Also stream the Place document
      _placeSubscription?.cancel();
      _placeSubscription = PlaceRepository.instance
          .streamSinglePlace(placeId)
          .listen((updatedPlace) {
            place.value = updatedPlace;
          });
    } catch (e) {
      AppLoggerHelper.error('Error streaming place comments: $e');
      isFetchingComments.value = false;
    }
  }

  // Check if user owns the comment
  Future<bool> isCommentOwner(String commentId) async {
    try {
      final userId = authRepo.getUserID;
      if (userId.isEmpty) return false;

      return await _commentRepository.isCommentOwner(commentId, userId);
    } catch (e) {
      return false;
    }
  }

  // Alias method for checkCommentOwnership
  Future<bool> checkCommentOwnership(String commentId) async {
    return await isCommentOwner(commentId);
  }

  // === HELPER METHODS ===

  CommentModel? _getCommentById(String commentId) {
    // Search in main comments
    final mainComment = _comments.firstWhereOrNull(
      (comment) => comment.id == commentId,
    );
    if (mainComment != null) return mainComment;

    // Search in replies
    for (final replyList in _replies.values) {
      final reply = replyList.firstWhereOrNull(
        (comment) => comment.id == commentId,
      );
      if (reply != null) return reply;
    }

    return null;
  }

  @override
  void onClose() {
    _commentsSubscription?.cancel();
    _placeSubscription?.cancel();
    _comments.clear();
    _replies.clear();
    _commentReactions.clear();
    _showRepliesMap.clear();
    super.onClose();
  }
}
