import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, FirebaseFirestore;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reviews_app/utils/helpers/network_manager.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';
import 'package:share_plus/share_plus.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
// import 'package:reviews_app/data/services/cloud_storage/supabase_storage_service.dart';
import 'package:reviews_app/data/repositories/media/media_repository.dart';
import 'package:reviews_app/features/admin/controllers/system_settings_controller.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/models/post_comment_model.dart';
import 'package:reviews_app/features/review/models/reply_model.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/features/review/screens/posts/widgets/place_picker_screen.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/features/review/screens/posts/widgets/post_detail_sheet.dart';
import 'package:reviews_app/data/services/media/media_editor_service.dart';
import 'package:reviews_app/features/review/screens/editor/video_editor_screen.dart';
import 'package:reviews_app/features/review/screens/posts/widgets/post_viewers_sheet.dart';

import 'package:dio/dio.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import '../../../data/repositories/authentication/authentication_repository.dart';
import '../../../data/repositories/place/place_repository.dart';
import '../../../data/services/cloud_storage/supabase_storage_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/logging/logger.dart';
import '../../../utils/popups/full_screen_loader.dart';
import '../../authentication/screens/login/login.dart';
import 'package:reviews_app/features/review/controllers/search_controller.dart';

import '../../personalization/models/user_model.dart';
import '../../../common/widgets/loaders/upload_progress_dialog.dart';
import '../../../../common/widgets/success_screen/success_screen.dart';
import '../../../../navigation_menu.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';

enum PostViewMode { list, grid }

class PostController extends GetxController {
  static PostController get instance => Get.find();

  // View mode for posts screen
  final Rx<PostViewMode> viewMode = PostViewMode.list.obs;

  void toggleViewMode() {
    viewMode.value = viewMode.value == PostViewMode.list
        ? PostViewMode.grid
        : PostViewMode.list;
  }

  AppLocalizations get txt => AppLocalizations.of(Get.context!);

  // Repositories & Services
  final postRepository = Get.put(PostRepository());
  final userController = UserController.instance;
  final placeController = PlaceController.instance;
  final notificationController = NotificationController.instance;

  // Observables
  // Observables
  final RxList<PostModel> allPosts = <PostModel>[].obs;
  final RxList<PostModel> featuredPosts = <PostModel>[].obs;
  final RxList<PostModel> topPosts = <PostModel>[].obs; // NEW: 10 Top Posts
  final RxBool isLoading = false.obs;

  // Pagination State
  final RxBool isLoadingMore = false.obs;
  DocumentSnapshot? lastDocument;
  bool hasMorePosts = true;
  final ScrollController scrollController = ScrollController();
  final RxString selectedCreatorId =
      ''.obs; // New: selected creator ID for filtering
  final RxString creatorId = ''.obs;

  RxBool get isAvatarSelected =>
      (selectedCreatorId.value == creatorId.value).obs;

  // Form controllers
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  final RxList<File> selectedImages = <File>[].obs;
  final RxList<File> selectedVideos = <File>[].obs;
  final RxDouble rating = 0.0.obs;
  final RxList<String> selectedCategories = <String>[].obs;
  final RxString selectedPlaceId = ''.obs;
  final RxString selectedPlaceName = ''.obs;
  final RxBool recommendToFriends = false.obs;
  final RxBool anonymous = false.obs;

  // Comment Editing State
  final RxBool isEditing = false.obs;
  final RxString editingCommentId = ''.obs;
  final RxString editingReplyId = ''.obs;
  final RxString editingParentId = ''.obs; // To track where a reply belongs
  final RxString editingInitialText = ''.obs;
  var activeRootCommentId = ''.obs; // متغير جديد لحفظ الجذر

  // Comments & Replies
  final RxMap<String, List<PostCommentModel>> postComments =
      <String, List<PostCommentModel>>{}.obs;
  final RxMap<String, List<ReplyModel>> replyReplies =
      <String, List<ReplyModel>>{}
          .obs; // Stores replies for ANY parent (Comment or Reply)
  final RxSet<String> loadedReplyComments =
      <String>{}.obs; // Track which parents have replies loaded

  final TextEditingController commentController = TextEditingController();
  final RxMap<String, double> downloadProgress = <String, double>{}.obs;
  final RxMap<String, double> uploadProgress = <String, double>{}.obs;

  StreamSubscription<List<PostModel>>? _allPostsSubscription;
  StreamSubscription<List<PostModel>>? _topPostsSubscription;
  StreamSubscription<PostModel>? _singlePostSubscription;
  final Map<String, StreamSubscription<List<PostCommentModel>>>
  _commentSubscriptions = {};

  // Reply State
  final RxString replyingToCommentId = ''.obs;
  final RxString replyingToUserName = ''.obs;
  final RxBool isReplying = false.obs;

  // Editing State
  // final RxString editingReplyId = ''.obs;
  // final RxString editingRootCommentId = ''.obs;
  // final RxString editingParentId = ''.obs;
  // final RxBool isEditing = false.obs;
  // final RxString editingInitialText = ''.obs;
  final TextEditingController replyController = TextEditingController();

  // Dynamic Limits from System Settings
  int get maxImages =>
      SystemSettingsController.instance.settings.value.maxPostImages;
  int get maxVideos =>
      SystemSettingsController.instance.settings.value.maxPostVideos;

  @override
  void onInit() {
    super.onInit();
    // Initialize scroll listener
    scrollController.addListener(_onScroll);
    fetchPosts(); // Initial fetch
    streamAllPosts(); // NEW: Listen to all posts in real-time
    streamTopPosts(); // NEW: Listen to top posts
  }

  /// Get real-time stream for a specific post
  Stream<PostModel?> streamPost(String postId) {
    return postRepository.getPostStream(postId);
  }

  /// Scroll listener for pagination
  void _onScroll() {
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent * 0.9 &&
        !isLoadingMore.value &&
        hasMorePosts) {
      loadMorePosts();
    }
  }

  /// Create new post
  Future<void> createPost() async {
    try {
      // 0. Check if global content creation is enabled
      if (!SystemSettingsController
          .instance
          .settings
          .value
          .globalContentCreationEnabled) {
        AppGuestInterceptor.showRestrictionPrompt(
          title: txt.creationPaused,
          message: txt.newPostCreationPaused,
        );
        return;
      }

      // 1. Check if user is restricted from creating content
      if (!userController.user.value.canCreateContent) {
        AppGuestInterceptor.showRestrictionPrompt(
          title: txt.restricted,
          message: txt.accountRestrictedFromCreating,
        );
        return;
      }

      if (AuthenticationRepository.instance.isGuestUser) {
        AppGuestInterceptor.showSignInPrompt();
        return;
      }

      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      if (contentController.text.trim().isEmpty) {
        AppLoaders.warningSnackBar(
          // title: 'Content Required',
          title: txt.contentRequired,
          // title: txt.co
          // message: 'Please write something about your Post',
          message: txt.pleaseWriteSomethingAboutYourPost,
        );
        return;
      }

      AppFullScreenLoader.openLoadingDialog(
        // 'Publishing your Post...',
        txt.publishingYourPost,
        AppImages.docerAnimation,
      );

      final postId = DateTime.now().millisecondsSinceEpoch.toString();

      // Upload images and videos concurrently for maximum speed
      final results = await Future.wait([
        uploadImages(postId),
        uploadVideos(postId),
      ]);

      final imageUrls = results[0];
      final videoUrls = results[1];

      final user = userController.user.value;
      final userId = user.id;
      if (userId == null || userId.isEmpty) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.errorSnackBar(
          // title: 'Error',
          title: txt.error,
          // message: 'User session not found. Please log in again.',
          message: txt.userSessionNotFound,
        );
        Get.to(() => LoginScreen());
        return;
      }

      final userName = anonymous.value ? 'Anonymous' : user.fullName;
      // final userName = anonymous.value ?  : user.fullName;
      final userAvatar = anonymous.value ? '' : user.profilePicture;

      final post = PostModel(
        id: postId,
        userId: userId,
        userName: userName,
        userAvatar: userAvatar,
        title: titleController.text.trim().isEmpty
            // ? 'Untitled Post'
            ? txt.untitledPost
            : titleController.text.trim(),
        content: contentController.text.trim(),
        images: imageUrls,
        videos: videoUrls,
        rating: rating.value > 0 ? rating.value : null,
        categories: selectedCategories.toList(),
        placeId: selectedPlaceId.value.isEmpty ? null : selectedPlaceId.value,
        placeName: selectedPlaceName.value.isEmpty
            ? null
            : selectedPlaceName.value,
        recommendToFriends: recommendToFriends.value,
        anonymous: anonymous.value,
        timestamp: DateTime.now(),
        isFeatured: rating.value >= 4.0,
        likeCount: 0,
        likedBy: [],
        savedBy: [],
        commentCount: 0,
        shareCount: 0,
      );

      await postRepository.createPost(post);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.logCreatedPost,
        targetId: postId,
        targetType: 'Post',
        metadata: {'title': post.title, 'isAnonymous': anonymous.value},
      );

      // Mark user as creator (PERMANENT FIX for Posts)
      try {
        if (userId.isNotEmpty) {
          await FirebaseFirestore.instance
              .collection('Users')
              .doc(userId)
              .update({'hasCreatedPlaces': true});
        }
      } catch (e) {
        AppLoggerHelper.error('Failed to mark user as creator: $e');
      }

      if (!anonymous.value) {
        notificationController.sendPostNotificationToFollowers(post);
      }

      resetForm();
      AppFullScreenLoader.stopLoading();

      // Close the creating screen and show success screen
      Get.off(
        () => SuccessScreen(
          image: AppImages.paymentSuccessfulAnimation,
          title: txt.success,
          subTitle: txt.yourPostHasBeenPublished,
          onPressed: () => Get.offAll(() => const NavigationMenu()),
        ),
      );
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        // message: 'Failed to create post: $e',
        message: '${txt.failedToCreatePost}: $e',
      );
    }
  }

  /// Wrapper for updatePostLocally
  void _updatePostLocally(PostModel updatedPost) {
    updatePostLocally(updatedPost);
  }

  /// Add comment to post (Optimistic)
  Future<void> addComment(String postId) async {
    try {
      final text = commentController.text.trim();
      if (text.isEmpty) return;

      final userId = userController.user.value.id!;
      // if (userId.isEmpty) {
      //   AppLoaders.warningSnackBar(
      //     // title: 'Sign In Required',
      //     title: txt.authenticationRequired,
      //     // message: 'Please sign in to comment',
      //     message: txt.pleaseSignInToComment,
      //   );
      //   return;
      // }
      
      if (userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
        AppGuestInterceptor.showSignInPrompt();
        return;
      }



      final userName = userController.user.value.fullName;
      final userAvatar = userController.user.value.profilePicture;

      // 1. Prepare Local Comment Model
      final newComment = PostCommentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Temporary ID
        postId: postId,
        userId: userId,
        userName: userName,
        userAvatar: userAvatar,
        comment: text,
        timestamp: DateTime.now(),
        likes: [],
        dislikes: [],
        repliesCount: 0,
      );

      // 2. Optimistic Update: Add to UI List
      final currentList = postComments[postId] ?? [];
      postComments[postId] = [newComment, ...currentList]; // Add to top

      // 3. Optimistic Update: Update Post Comment Count
      final post = allPosts.firstWhereOrNull((p) => p.id == postId);
      if (post != null) {
        final updatedPost = post.copyWith(commentCount: post.commentCount + 1);
        _updatePostLocally(updatedPost);
      }

      // Clear input immediately for better UX
      commentController.clear();

      // 4. Server Call
      await postRepository.addComment(
        postId,
        text,
        userId,
        userName,
        userAvatar,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logAddedComment,
        targetId: postId,
        targetType: 'Post',
        metadata: {'comment': text},
      );

      // 5. Notification Logic
      if (post != null && post.userId != userId) {
        notificationController.sendPostCommentNotification(
          targetUserId: post.userId,
          postId: postId,
          postTitle: post.title,
          comment: text,
        );
      }
    } catch (e) {
      // 6. Revert on Failure is complex due to ID mismatch (temp ID vs server ID).
      // Ideally, we would reload comments or remove the specific temp comment.
      // For MVP, we'll reload comments to ensure consistency.
      fetchComments(postId);

      // Also Revert Post Count
      final post = allPosts.firstWhereOrNull((p) => p.id == postId);
      if (post != null) {
        final updatedPost = post.copyWith(
          commentCount: (post.commentCount - 1).clamp(0, 999999),
        );
        _updatePostLocally(updatedPost);
      }

      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        // message: 'Failed to add comment: $e',
        message: '${txt.failedToAddComment}: $e',
      );
    }
  }

  final RxMap<String, DocumentSnapshot?> commentCursors =
      <String, DocumentSnapshot?>{}.obs;
  final RxMap<String, bool> isFetchingComments = <String, bool>{}.obs;
  final RxMap<String, bool> hasMoreComments = <String, bool>{}.obs;

  /// Fetch initial comments
  Future<void> fetchComments(String postId) async {
    try {
      isFetchingComments[postId] = true;
      hasMoreComments[postId] = true;
      commentCursors[postId] = null;
      // postComments[postId] = []; // Removed: Let stream handle initial state or clear if needed

      // Start real-time stream for comments
      streamComments(postId);

      final (comments, cursor) = await postRepository.fetchComments(
        postId: postId,
        limit: 15,
      );

      if (comments.length < 15) {
        hasMoreComments[postId] = false;
      }

      if (comments.isNotEmpty) {
        commentCursors[postId] = cursor;
      }

      // Initial fetch to populate fast, then stream keeps it updated
      postComments[postId] = comments;
    } catch (e) {
      AppLoggerHelper.error('Error fetching comments: $e');
    } finally {
      isFetchingComments[postId] = false;
    }
  }

  /// Sets up a real-time stream for comments
  void streamComments(String postId) {
    if (_commentSubscriptions.containsKey(postId)) return;

    _commentSubscriptions[postId] = postRepository
        .getCommentsStream(postId)
        .listen(
          (comments) {
            final currentList = postComments[postId] ?? [];

            // Robust Merge Logic
            for (var newComment in comments) {
              // 1. Check by ID (Update existing)
              final index = currentList.indexWhere(
                (c) => c.id == newComment.id,
              );
              if (index != -1) {
                currentList[index] = newComment;
                continue;
              }

              // 2. Check for Optimistic Duplicates (Same user, same text, within recent time)
              // This prevents showing both "TempID" and "RealID" for the same comment
              final optimisticIndex = currentList.indexWhere(
                (c) =>
                    c.userId == newComment.userId &&
                    c.comment == newComment.comment &&
                    (c.id.length > 20 || int.tryParse(c.id) != null),
              ); // Heuristic for temp ID vs UUID

              if (optimisticIndex != -1) {
                // Replace optimistic with real
                currentList[optimisticIndex] = newComment;
                continue;
              }

              // 3. Insert New Comment (Maintain Sort Order: Newest First)
              // We assume stream returns sorted, but we must place it correctly in our mixed list
              bool inserted = false;
              for (int i = 0; i < currentList.length; i++) {
                if (newComment.timestamp.isAfter(currentList[i].timestamp)) {
                  currentList.insert(i, newComment);
                  inserted = true;
                  break;
                }
              }
              if (!inserted) {
                currentList.add(newComment);
              }
            }

            // Final Safety: Deduplicate by ID just in case
            final uniqueList = <String, PostCommentModel>{};
            for (var c in currentList) {
              uniqueList[c.id] = c;
            }

            postComments[postId] = uniqueList.values.toList()
              ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
          },
          onError: (error) {
            AppLoggerHelper.error('Error in comments stream: $error');
          },
        );
  }

  /// Load more comments
  Future<void> loadMoreComments(String postId) async {
    if (isFetchingComments[postId] == true ||
        hasMoreComments[postId] == false ||
        commentCursors[postId] == null) {
      return;
    }

    try {
      isFetchingComments[postId] = true;

      final (newComments, cursor) = await postRepository.fetchComments(
        postId: postId,
        limit: 15,
        startAfter: commentCursors[postId],
      );

      if (newComments.length < 15) {
        hasMoreComments[postId] = false;
      }

      if (newComments.isNotEmpty) {
        commentCursors[postId] = cursor;
        final currentList = postComments[postId] ?? [];
        final currentIds = currentList.map((e) => e.id).toSet();
        final uniqueNewComments = newComments
            .where((c) => !currentIds.contains(c.id))
            .toList();

        if (uniqueNewComments.isNotEmpty) {
          postComments[postId] = [...currentList, ...uniqueNewComments];
        } else {
          // If we fetched new comments but all were duplicates,
          // it means we might have overlapped with stream.
          // Just keep current list or handle as needed.
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error loading more comments: $e');
    } finally {
      isFetchingComments[postId] = false;
    }
  }

  // Deprecated: void streamComments(String postId)

  /// Get saved posts stream
  Stream<List<PostModel>> getSavedPostsStream() {
    final userId = userController.user.value.id;
    if (userId == null || userId.isEmpty) {
      return Stream.value([]);
    }
    return postRepository.getSavedPosts(userId);
  }

  /// Toggle like on post (Optimistic)
  Future<void> toggleLike(String postId) async {
    final userId = userController.user.value.id;
    if (userId == null || userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
      // AppLoaders.warningSnackBar(
      //   // title: 'Sign In Required',
      //   title: txt.authenticationRequired,
      //   // message: 'Please sign in to like posts',
      //   message: txt.pleaseSignInToLikePosts,
      // );
       AppGuestInterceptor.showSignInPrompt();
        return;
    }

   


    // 1. Find the post
    final post = allPosts.firstWhereOrNull((p) => p.id == postId);
    if (post == null) return;

    // 2. Prepare Optimistic Update
    final isLiked = post.likedBy.contains(userId);
    final List<String> newLikedBy = List.from(post.likedBy);
    int newCount = post.likeCount;

    if (isLiked) {
      newLikedBy.remove(userId);
      newCount = (newCount - 1).clamp(0, 999999);
    } else {
      newLikedBy.add(userId);
      newCount++;
    }

    final updatedPost = post.copyWith(likedBy: newLikedBy, likeCount: newCount);

    // 3. Apply Local Update Immediately
    _updatePostLocally(updatedPost);

    try {
      // 4. Perform Server Update
      await postRepository.toggleLike(postId, userId);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: isLiked ? txt.logUnlikedPost : txt.logLikedPost,
        targetId: postId,
        targetType: 'Post',
        metadata: {'title': post.title},
      );

      // 5. Send Notification (if liked)
      // if (!isLiked && post.userId != userId) {
      if (!isLiked) {
        notificationController.sendPostLikeNotification(
          targetUserId: post.userId,
          postId: postId,
          postTitle: post.title,
        );
      }
    } catch (e) {
      // 6. Revert on Failure
      _updatePostLocally(post);
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        message: '${txt.failedToToggleLike}: $e',
      );
    }
  }

  /// Toggle save/wishlist on post (Optimistic)
  Future<void> toggleSave(String postId) async {
    final userId = userController.user.value.id;
    if (userId == null || userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
      // AppLoaders.warningSnackBar(
      //   // title: 'Sign In Required',
      //   title: txt.authenticationRequired,
      //   // message: 'Please sign in to save posts',
      //   message: txt.pleaseSignInToSavePosts,
      // );
      // return;
       AppGuestInterceptor.showSignInPrompt();
        return;
    }

    // 1. Find the post
    final post = allPosts.firstWhereOrNull((p) => p.id == postId);
    if (post == null) return;

    // 2. Prepare Optimistic Update
    final isSaved = post.savedBy.contains(userId);
    final List<String> newSavedBy = List.from(post.savedBy);

    if (isSaved) {
      newSavedBy.remove(userId);
    } else {
      newSavedBy.add(userId);
    }

    final updatedPost = post.copyWith(savedBy: newSavedBy);

    // 3. Apply Local Update Immediately
    _updatePostLocally(updatedPost);

    try {
      // 4. Perform Server Update
      await postRepository.toggleSave(postId, userId);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: isSaved ? txt.logRemovedPostSave : txt.logSavedPost,
        targetId: postId,
        targetType: 'Post',
        metadata: {'title': post.title},
      );
    } catch (e) {
      // 5. Revert on Failure
      _updatePostLocally(post);
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        // message: 'Failed to toggle save: $e',
        message: '${txt.failedToToggleSave}: $e',
      );
    }
  }

  /// Record post view (Optimistic)
  // Future<void> recordPostView(PostModel post) async {
  //   // 1. Optimistic Update (Increment view count locally)
  //   final updatedPost = post.copyWith(viewCount: post.viewCount + 1);
  //   _updatePostLocally(updatedPost);

  //   try {
  //     final userId = userController.user.value.id;
  //     if (userId != null && userId.isNotEmpty) {
  //       await postRepository.incrementPostView(post.id, userId);
  //     }
  //   } catch (e) {
  //     AppLoggerHelper.error('Error recording post view: $e');
  //   }
  // }
  Future<void> recordPostView(PostModel post) async {
    try {
      final userId = userController.user.value.id;
      if (userId == null || userId.isEmpty) return;
      // 1. Optimistic Update (Increment view count locally)

      bool isNewView = await postRepository.incrementPostView(post.id, userId);

      if (isNewView) {
        final updatedPost = post.copyWith(viewCount: post.viewCount + 1);
        _updatePostLocally(updatedPost);
      } else {
        AppLoggerHelper.debug('User already viewed this post. No increment.');
      }
    } catch (e) {
      AppLoggerHelper.error('Error recording post view: $e');
    }
  }

  /// Process loaded comments to fetch their replies
  void processLoadedComments(String postId, List<PostCommentModel> comments) {
    for (var comment in comments) {
      loadReplies(postId, comment.id);
    }
  }

  /// Recursively load replies
  void loadReplies(String postId, String parentId) {
    // if (loadedReplyComments.contains(parentId)) return; // Allow refreshing/live updates?
    // Provide a way to avoid double subscription?
    // For now, let's just listen.

    loadedReplyComments.add(parentId);
    postRepository.getRepliesStream(postId, parentId).listen((replies) {
      replyReplies[parentId] = replies;

      // Recursively load replies for these replies
      for (var reply in replies) {
        loadReplies(postId, reply.id);
      }
    });
  }

  /// Show viewers sheet
  void showPostViewers(PostModel post) {
    if (Get.context != null) {
      PostViewersSheet.show(Get.context!, post.id);
    }
  }

  // --- Prepare for Edit ---
  // void prepareEdit(
  //   String replyId,
  //   String currentText, {
  //   String? rootId,
  //   String? parentId,
  // }) {
  //   cancelReply();
  //   editingReplyId.value = replyId;
  //   // editingRootCommentId.value = rootId ?? '';
  //   editingParentId.value = parentId ?? '';
  //   editingInitialText.value = currentText;
  //   commentController.text = currentText;
  //   isEditing.value = true;
  // }

  // void cancelEdit() {
  //   editingReplyId.value = '';
  //   // editingRootCommentId.value = '';
  //   editingParentId.value = '';
  //   editingInitialText.value = '';
  //   commentController.clear();
  //   isEditing.value = false;
  // }

  // --- Prepare for Reply ---
  void prepareReply(String commentId, String userName, String rootId) {
    cancelEdit();
    replyingToCommentId.value = commentId;
    replyingToUserName.value = userName;
    activeRootCommentId.value = rootId;
    isReplying.value = true;
  }

  void cancelReply() {
    replyingToCommentId.value = '';
    replyingToUserName.value = '';
    isReplying.value = false;
  }

  /// Toggle like on comment

  Future<void> toggleCommentLike(
    String postId,
    String commentId,
    String userId,
    PostCommentModel comment,
  ) async {
    // Optimistic Update
    final currentList = postComments[postId] ?? [];
    final index = currentList.indexWhere((c) => c.id == commentId);
    if (index == -1) return;

    final oldComment = currentList[index];
    final isLiked = oldComment.likes.contains(userId);
    final isDisliked = oldComment.dislikes.contains(userId);

    var newLikes = List<String>.from(oldComment.likes);
    var newDislikes = List<String>.from(oldComment.dislikes);

    if (isLiked) {
      newLikes.remove(userId);
    } else {
      newLikes.add(userId);
      // Remove dislike if exists
      if (isDisliked) newDislikes.remove(userId);
    }

    final newComment = oldComment.copyWith(
      likes: newLikes,
      dislikes: newDislikes,
    );
    final newList = List<PostCommentModel>.from(currentList);
    newList[index] = newComment;
    postComments[postId] = newList;

    try {
      AppLoggerHelper.info('toggling comment like');
      await postRepository.toggleCommentLike(postId, commentId, userId);

      // Pro Logging
      if (!isLiked) {
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logLikedComment,
          targetId: commentId,
          targetType: 'Comment',
          metadata: {'postId': postId, 'comment': comment.comment},
        );
      }

      if (!oldComment.likes.contains(userId)) {
        notificationController.sendCommentLikeNotification(
          targetUserId: comment.userId,
          postId: postId,
          postTitle: '',
          comment: comment.comment,
          likerId: userId,
          likerName: userController.user.value.fullName,
          likerAvatar: userController.user.value.profilePicture,
        );
      }
    } catch (e) {
      // Revert
      final revertList = List<PostCommentModel>.from(
        postComments[postId] ?? [],
      );
      if (index < revertList.length) {
        revertList[index] = oldComment;
        postComments[postId] = revertList;
      }
      AppLoggerHelper.error('Error toggling comment like: $e');
    }
  }

  /// Toggle dislike on comment
  Future<void> toggleCommentDislike(
    String postId,
    String commentId,
    String userId,
  ) async {
    // Optimistic Update
    final currentList = postComments[postId] ?? [];
    final index = currentList.indexWhere((c) => c.id == commentId);
    if (index == -1) return;

    final oldComment = currentList[index];
    final isLiked = oldComment.likes.contains(userId);
    final isDisliked = oldComment.dislikes.contains(userId);

    var newLikes = List<String>.from(oldComment.likes);
    var newDislikes = List<String>.from(oldComment.dislikes);

    if (isDisliked) {
      newDislikes.remove(userId);
    } else {
      newDislikes.add(userId);
      // Remove like if exists
      if (isLiked) newLikes.remove(userId);
    }

    final newComment = oldComment.copyWith(
      likes: newLikes,
      dislikes: newDislikes,
    );
    final newList = List<PostCommentModel>.from(currentList);
    newList[index] = newComment;
    postComments[postId] = newList;

    try {
      AppLoggerHelper.info('toggling comment dislike');
      await postRepository.toggleCommentDislike(postId, commentId, userId);

      // Pro Logging
      if (!isDisliked) {
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logDislikedComment,
          targetId: commentId,
          targetType: 'Comment',
          metadata: {'postId': postId, 'comment': oldComment.comment},
        );
      }
    } catch (e) {
      // Revert
      final revertList = List<PostCommentModel>.from(
        postComments[postId] ?? [],
      );
      if (index < revertList.length) {
        revertList[index] = oldComment;
        postComments[postId] = revertList;
      }
      AppLoggerHelper.error('Error toggling comment dislike: $e');
    }
  }

  /// Helper to get replies (recursive)
  List<ReplyModel> getNestedReplies(String parentId) {
    return replyReplies[parentId] ?? [];
  }

  /// Helper to check if has replies
  bool hasReplies(String parentId) {
    // If not loaded yet, we might rely on 'repliesCount' from model?
    // But for stream map checking:
    return (replyReplies[parentId] ?? []).isNotEmpty;
  }

  /// Add Reply to comment/reply (Optimistic)
  Future<void> addReply(
    String postId,
    String parentId, {
    String? rootCommentId,
  }) async {
    try {
      final text = commentController.text.trim();
      if (text.isEmpty) return;

      final userId = userController.user.value.id!;
      final userName = userController.user.value.fullName;
      final userAvatar = userController.user.value.profilePicture;

      // 1. Prepare Reply Model
      final reply = ReplyModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        userName: userName,
        userAvatar: userAvatar,
        replyText: text,
        parentReplyId: parentId,
        timestamp: DateTime.now(),
        likes: [],
        dislikes: [],
      );

      // 2. Optimistic Update
      final current = replyReplies[parentId] ?? [];
      replyReplies[parentId] = [
        reply,
        ...current,
      ]; // Prepend (Newest first locally, but stream usually is Oldest first?)
      // Note: Stream is usually Oldest First for conversation flow.
      // If we prepend here, it might look weird if others are sorted differently.
      // Let's Append if we match stream, or Prepend if we want to see it immediately at top.
      // Recursive widget sorts? "Oldest first usually".
      // So detailed implementation: append.
      // But for feedback, let's just add it.

      // Update reply count in parent if possible helper exists?
      // For now just list update.

      // Clear input
      commentController.clear();
      cancelReply();
      // 3. Server Call
      final rootId = activeRootCommentId.value;
      // await postRepository.addReply(postId, parentId, reply);
      await postRepository.addReply(postId, rootId, reply);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logRepliedToComment,
        targetId: parentId,
        targetType: 'Reply',
        metadata: {'postId': postId, 'reply': text, 'rootCommentId': rootId},
      );

      // 4. Notification
      final targetUserId = _getReplyTargetUserId(postId, parentId);
      if (targetUserId.isNotEmpty) {
        notificationController.sendReplyNotification(
          targetUserId: targetUserId,
          postId: postId,
          postTitle: '',
          reply: text,
          replierId: userId,
          replierName: userName,
          replierAvatar: userAvatar,
          commentId: rootId,
          replyId: reply.id,
        );
      }
    } catch (e) {
      // AppLoaders.errorSnackBar(title: 'Error', message: 'Failed to reply: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: '${txt.failedToReply}: $e',
      );
      // Revert logic
      loadReplies(postId, parentId);
    }
  }

  /// Helper to find target user ID for reply
  String _getReplyTargetUserId(String postId, String parentId) {
    // 1. Check if parentId is a Root Comment
    final comments = postComments[postId] ?? [];
    final comment = comments.firstWhereOrNull((c) => c.id == parentId);
    if (comment != null) return comment.userId;

    // 2. Check if parentId is a Reply
    for (var replies in replyReplies.values) {
      final reply = replies.firstWhereOrNull((r) => r.id == parentId);
      if (reply != null) return reply.userId;
    }
    return '';
  }

  /// Delete Comment
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      // Optimistic Remove
      final currentList = postComments[postId] ?? [];
      postComments[postId] = currentList
          .where((c) => c.id != commentId)
          .toList();

      // Decrement Post Count
      final post = allPosts.firstWhereOrNull((p) => p.id == postId);
      if (post != null) {
        updatePostLocally(
          post.copyWith(commentCount: (post.commentCount - 1).clamp(0, 9999)),
        );
      }

      await postRepository.deleteComment(postId, commentId);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logDeletedComment,
        targetId: commentId,
        targetType: 'Comment',
        metadata: {'postId': postId},
      );
    } catch (e) {
      // Revert (Refresh)
      fetchComments(postId);
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        // message: 'Failed to delete comment: $e',
        message: '${txt.failedToDeleteComment}: $e',
      );
    }
  }

  /// Delete Reply
  Future<void> deleteReply(
    String postId,
    String rootCommentId, // For Firestore path
    String parentId, // For local state
    String replyId,
  ) async {
    try {
      // Optimistic Remove
      final currentReplies = replyReplies[parentId] ?? [];
      replyReplies[parentId] = currentReplies
          .where((r) => r.id != replyId)
          .toList();

      // Decrement Reply Count in Parent (if it's a comment)
      final commentsList = postComments[postId] ?? [];
      final commentIndex = commentsList.indexWhere((c) => c.id == parentId);
      if (commentIndex != -1) {
        final comment = commentsList[commentIndex];
        final updatedComment = comment.copyWith(
          repliesCount: (comment.repliesCount - 1).clamp(0, 9999),
        );
        final newList = List<PostCommentModel>.from(commentsList);
        newList[commentIndex] = updatedComment;
        postComments[postId] = newList;
      }

      // Root increment decrement
      final rootIndex = commentsList.indexWhere((c) => c.id == rootCommentId);
      if (rootIndex != -1 && rootCommentId != parentId) {
        final comment = commentsList[rootIndex];
        final updatedComment = comment.copyWith(
          repliesCount: (comment.repliesCount - 1).clamp(0, 9999),
        );
        final newList = List<PostCommentModel>.from(postComments[postId] ?? []);
        newList[rootIndex] = updatedComment;
        postComments[postId] = newList;
      }

      await postRepository.deleteReply(postId, rootCommentId, replyId);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logDeletedReply,
        targetId: replyId,
        targetType: 'Reply',
        metadata: {'postId': postId, 'rootCommentId': rootCommentId},
      );
    } catch (e) {
      // Revert
      loadReplies(postId, parentId);
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToDeleteReply,
      );
    }
  }

  /// Toggle Like on Reply
  Future<void> toggleReplyLike(
    String postId,
    String rootCommentId, // Added for path
    String parentId,
    String replyId,
    String userId,
    ReplyModel reply,
  ) async {
    // Optimistic Update
    final currentReplies = replyReplies[parentId] ?? [];
    final index = currentReplies.indexWhere((r) => r.id == replyId);
    if (index == -1) return;

    final oldReply = currentReplies[index];
    final isLiked = oldReply.likes.contains(userId);
    final isDisliked = oldReply.dislikes.contains(userId);

    List<String> newLikes = List.from(oldReply.likes);
    List<String> newDislikes = List.from(oldReply.dislikes);

    if (isLiked) {
      newLikes.remove(userId);
    } else {
      newLikes.add(userId);
      if (isDisliked) newDislikes.remove(userId);
    }

    final updatedReply = oldReply.copyWith(
      likes: newLikes,
      dislikes: newDislikes,
    );
    final newList = List<ReplyModel>.from(currentReplies);
    newList[index] = updatedReply;
    replyReplies[parentId] = newList;
    replyReplies.refresh();

    try {
      await postRepository.toggleReplyLike(
        postId,
        rootCommentId,
        replyId,
        userId,
      );

      // Pro Logging
      if (!isLiked) {
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logLikedReply,
          targetId: replyId,
          targetType: 'Reply',
          metadata: {
            'postId': postId,
            'rootCommentId': rootCommentId,
            'reply': reply.replyText,
          },
        );
      }

      // if (!isLiked && reply.userId != userId) {
      if (!isLiked) {
        notificationController.sendReplyLikeNotification(
          targetUserId: reply.userId,
          postId: postId,
          replyText: reply.replyText,
          likerId: userId,
          likerName: userController.user.value.fullName,
          likerAvatar: userController.user.value.profilePicture,
          commentId: rootCommentId,
          replyId: replyId,
        );
      }
    } catch (e) {
      // Revert
      final revertList = List<ReplyModel>.from(replyReplies[parentId] ?? []);
      if (index < revertList.length) {
        revertList[index] = oldReply;
        replyReplies[parentId] = revertList;
        replyReplies.refresh();
      }
      AppLoggerHelper.error('Error toggling reply like: $e');
    }
  }

  /// Toggle Dislike on Reply
  Future<void> toggleReplyDislike(
    String postId,
    String rootCommentId, // Added for path
    String parentId,
    String replyId,
    String userId,
  ) async {
    // Optimistic Update
    final currentReplies = replyReplies[parentId] ?? [];
    final index = currentReplies.indexWhere((r) => r.id == replyId);
    if (index == -1) return;

    final oldReply = currentReplies[index];
    final isLiked = oldReply.likes.contains(userId);
    final isDisliked = oldReply.dislikes.contains(userId);

    List<String> newLikes = List.from(oldReply.likes);
    List<String> newDislikes = List.from(oldReply.dislikes);

    if (isDisliked) {
      newDislikes.remove(userId);
    } else {
      newDislikes.add(userId);
      if (isLiked) newLikes.remove(userId);
    }

    final updatedReply = oldReply.copyWith(
      likes: newLikes,
      dislikes: newDislikes,
    );
    final newList = List<ReplyModel>.from(currentReplies);
    newList[index] = updatedReply;
    replyReplies[parentId] = newList;
    replyReplies.refresh();

    try {
      await postRepository.toggleReplyDislike(
        postId,
        rootCommentId,
        replyId,
        userId,
      );

      // Pro Logging
      if (!isDisliked) {
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logDislikedReply,
          targetId: replyId,
          targetType: 'Reply',
          metadata: {
            'postId': postId,
            'rootCommentId': rootCommentId,
            'reply': oldReply.replyText,
          },
        );
      }
    } catch (e) {
      // Revert
      final revertList = List<ReplyModel>.from(replyReplies[parentId] ?? []);
      if (index < revertList.length) {
        revertList[index] = oldReply;
        replyReplies[parentId] = revertList;
        replyReplies.refresh();
      }
      AppLoggerHelper.error('Error toggling reply dislike: $e');
    }
  }

  /// Navigate to mentioned place
  Future<void> navigateToMentionedPlace(String placeId) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );
      final place = await PlaceRepository.instance.getPlaceById(placeId);
      Get.back();
      if (place != null) {
        Get.to(() => PlaceDetailsScreen(place: place));
      } else {
        // AppLoaders.errorSnackBar(title: 'Error', message: 'Place not found');
        AppLoaders.errorSnackBar(title: txt.error, message: txt.placeNotFound);
      }
    } catch (e) {
      Get.back();
      // AppLoaders.errorSnackBar(title: txt.error, message: 'Failed to load: $e');
      AppLoaders.errorSnackBar(title: txt.error, message: txt.failedToLoad(e));
    }
  }

  /// Share post
  Future<void> sharePost(PostModel post) async {
    try {
      // 1. Optimistic UI Update
      final updatedPost = post.copyWith(shareCount: post.shareCount + 1);
      updatePostLocally(updatedPost);

      // final String text =
      //     'Check out this Post! \n\n${post.content}${post.placeName != null ? '\n\nLocation: ${post.placeName}' : ''}';

      // Build localized message
      final locationText = post.placeName != null
          ? '\n\n${txt.postLocation(post.placeName!)}'
          : '';

      final String text = txt.postContentAndLocation(
        '${txt.checkOutThisPost} \n\n${post.content}',
        locationText,
      );

      if (post.images.isNotEmpty || post.videos.isNotEmpty) {
        final firstMedia = post.images.isNotEmpty
            ? post.images.first
            : post.videos.first;
        await SharePlus.instance.share(
          ShareParams(text: '$text \n\n$firstMedia'),
        );
      } else {
        SharePlus.instance.share(ShareParams(text: text));
      }

      // 2. Server Update
      await postRepository.incrementShareCount(post.id);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logSharedPost,
        targetId: post.id,
        targetType: 'Post',
        metadata: {'title': post.title},
      );
    } catch (e) {
      // 3. Revert on failure
      updatePostLocally(post);
      // AppLoaders.errorSnackBar(title: 'Error', message: 'Failed to share: $e');
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        // message: 'Failed to share media: $e',
        message: txt.failedToShare,
      );
    }
  }

  /// Share specific media (image/video)
  Future<void> shareMedia(String url) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final path = '${tempDir.path}/${url.split('/').last}';

      await Dio().download(url, path);

      // await SharePlus.instance.shareXFiles([XFile(path)]);
      await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        // message: 'Failed to share media: $e',
        message: '${txt.failedToShareMedia}: $e',
      );
    }
  }

  /// Helper to upload multiple videos in parallel with HD compression and Progress
  Future<List<String>> uploadVideos(String postId) async {
    final context = Get.context;
    if (context == null) return [];

    final l10n = AppLocalizations.of(context);
    final mediaRepository = Get.put(MediaRepository());
    final user = userController.user.value;
    final userId = user.id;

    if (userId == null || userId.isEmpty) {
      AppLoggerHelper.error('User ID is null or empty. Cannot upload videos.');
      return [];
    }

    if (selectedVideos.isEmpty) return [];

    // Reactive variables for the progress dialog
    final totalProgress = 0.0.obs;
    final currentStatus = l10n.processing.obs;
    final uploadedSizeStr = ''.obs;
    final totalSizeStr = ''.obs;

    // Show the premium progress dialog
    UploadProgressDialog.show(
      progress: totalProgress,
      status: currentStatus,
      uploadedSize: uploadedSizeStr,
      totalSize: totalSizeStr,
    );

    try {
      final List<String> uploadedUrls = [];
      final int totalCount = selectedVideos.length;

      for (int i = 0; i < totalCount; i++) {
        final video = selectedVideos[i];
        final String _ = video.path;
        final File videoFile = File(video.path);
        final int fileSizeInBytes = await videoFile.length();
        final double fileSizeMB = fileSizeInBytes / (1024 * 1024);

        totalSizeStr.value = '${fileSizeMB.toStringAsFixed(1)} MB';
        // currentStatus.value ='${AppLocalizations.of(Get.context!).upload} (${i + 1}/$totalCount)';
        // currentStatus.value = 'Uploading (${i + 1}/$totalCount)';
        currentStatus.value = txt.processingVideoWithCount(i + 1, totalCount);

        final String timestamp = DateTime.now().millisecondsSinceEpoch
            .toString();
        final String uniqueName = 'VID_$timestamp.mp4';
        final String storagePath = 'Posts/Videos/$userId/$postId';

        final url = await mediaRepository.uploadVideoFileInStorage(
          file: videoFile,
          path: storagePath,
          videoName: uniqueName,
          onProgress: (progress) {
            // progress is 0-100 from MediaRepository (compression or upload)
            // For now, let's treat compression and upload as one progress sequence
            // To make it look smoother, we can say if progress < 100 during compression,
            // we show "Compressing", and then "Uploading".
            // However, MediaRepository currently pipes raw progress.

            // Simplified progress mapping for UI
            final double batchProgress = (i + (progress / 100)) / totalCount;
            totalProgress.value = batchProgress;

            final double uploadedMB =
                ((progress / 100) * fileSizeInBytes) / (1024 * 1024);
            uploadedSizeStr.value = '${uploadedMB.toStringAsFixed(1)} MB';
          },
        );

        uploadedUrls.add(url);
      }

      totalProgress.value = 1.0;
      currentStatus.value = l10n.done;

      // Close dialog after success
      if (Get.isDialogOpen ?? false) Get.back();

      return uploadedUrls;
    } catch (e) {
      AppLoggerHelper.error('Video upload failed: $e');
      if (Get.isDialogOpen ?? false) Get.back();
      rethrow;
    }
  }

  /// Download media to gallery (Non-Blocking)
  Future<void> downloadMedia(String url, bool isVideo) async {
    try {
      // Check permissions
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final request = await Gal.requestAccess();
        if (!request) {
          AppLoaders.warningSnackBar(
            // title: 'Permission Denied',
            title: txt.permissionDenied,
            message: txt.pleaseGrantStoragePermission,
          );
          return;
        }
      }

      // Start non-blocking progress
      downloadProgress[url] = 0.01; // Initialize

      final tempDir = await getTemporaryDirectory();
      final name = url.split('/').last.split('?').first; // Clean name
      final path = '${tempDir.path}/$name';

      await Dio().download(
        url,
        path,
        onReceiveProgress: (count, total) {
          if (total > 0) {
            downloadProgress[url] = count / total;
          }
        },
      );

      if (isVideo) {
        await Gal.putVideo(path);
      } else {
        await Gal.putImage(path);
      }

      downloadProgress.remove(url);

      AppLoaders.successSnackBar(
        // title: 'Success',
        title: txt.success,
        message: txt.mediaSavedToGallery,
      );
    } catch (e) {
      downloadProgress.remove(url);
      AppLoaders.errorSnackBar(
        // title: 'Error',
        title: txt.error,
        message: '${txt.failedToSaveMedia}: $e',
      );
    }
  }

  /// Update post
  Future<void> updatePost(String postId, String title, String content) async {
    try {
      await postRepository.updatePost(postId, {
        'title': title,
        'content': content,
      });

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.logUpdatedPost,
        targetId: postId,
        targetType: 'Post',
        metadata: {'newTitle': title},
      );

      // AppLoaders.successSnackBar(title: 'Success', message: 'Post updated');
      AppLoaders.successSnackBar(title: txt.success, message: txt.postUpdated);
    } catch (e) {
      // AppLoaders.errorSnackBar(title: txt.error, message: 'Failed to update: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: '${txt.failedToUpdate}: $e',
      );
    }
  }

  /// Helper to update post in all lists
  void updatePostLocally(PostModel updatedPost) {
    void updateInList(RxList<PostModel> list) {
      final index = list.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        list[index] = updatedPost;
      }
    }

    updateInList(allPosts);
    updateInList(featuredPosts);
    updateInList(topPosts);

    // Sync with Search Results
    if (Get.isRegistered<AppSearchController>()) {
      updateInList(AppSearchController.instance.postResults);
    }
  }

  /// Delete post
  Future<void> deletePostById(String postId) async {
    try {
      await postRepository.deletePost(postId);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.logDeletedPost,
        targetId: postId,
        targetType: 'Post',
      );

      // AppLoaders.successSnackBar(title: 'Success', message: 'Post deleted');
      AppLoaders.successSnackBar(title: txt.success, message: txt.postDeleted);
      Get.back();
    } catch (e) {
      // AppLoaders.errorSnackBar(title: 'Error', message: 'Failed to delete: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: '${txt.failedToDelete}: $e',
      );
    }
  }

  /// Update comment
  Future<void> updateComment(
    String postId,
    String commentId,
    String newText,
  ) async {
    // Optimistic Update
    final currentList = postComments[postId] ?? [];
    final index = currentList.indexWhere((c) => c.id == commentId);
    if (index == -1) return;

    final oldComment = currentList[index];
    final updatedComment = oldComment.copyWith(comment: newText);

    final newList = List<PostCommentModel>.from(currentList);
    newList[index] = updatedComment;
    postComments[postId] = newList;

    try {
      await postRepository.updateComment(postId, commentId, newText);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logUpdatedComment,
        targetId: commentId,
        targetType: 'Comment',
        metadata: {'postId': postId, 'newText': newText},
      );

      // AppLoaders.successSnackBar(title: 'Success', message: 'Comment updated');
      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.commentUpdated,
      );
    } catch (e) {
      // Revert
      final revertList = List<PostCommentModel>.from(
        postComments[postId] ?? [],
      );
      if (index < revertList.length) {
        revertList[index] = oldComment;
        postComments[postId] = revertList;
      }
      // AppLoaders.errorSnackBar(title: 'Error', message: 'Failed to update: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: '${txt.failedToUpdate}: $e',
      );
    }
  }

  /// Prepare for editing a comment/reply
  void prepareEdit(
    String id,
    String initialText, {
    bool isReply = false,
    String? parentId,
  }) {
    isEditing.value = true;
    editingInitialText.value = initialText;
    commentController.text = initialText;

    if (isReply) {
      editingReplyId.value = id;
      editingCommentId.value = '';
      editingParentId.value = parentId ?? '';
    } else {
      editingCommentId.value = id;
      editingReplyId.value = '';
      editingParentId.value = '';
    }
  }

  /// Cancel editing
  void cancelEdit() {
    isEditing.value = false;
    editingCommentId.value = '';
    editingReplyId.value = '';
    editingParentId.value = '';
    editingInitialText.value = '';
    commentController.clear();
  }

  /// Prepare for replying
  // void prepareReply(String commentId, String userName, String rootCommentId) {
  //   // Cancel editing if replying
  //   cancelEdit();

  //   replyingToCommentId.value = commentId;
  //   replyingToUserName.value = userName;
  //   activeRootCommentId.value = rootCommentId;
  //   isReplying.value = true;
  // }

  /// Cancel reply
  // void cancelReply() {
  //   replyingToCommentId.value = '';
  //   replyingToUserName.value = '';
  //   isReplying.value = false;
  //   // We don't necessarily clear activeRootCommentId here as it might be needed for the sheet
  // }

  /// Update reply
  Future<void> updateReply(
    String postId,
    String rootCommentId, // For path
    String parentId, // For local state
    String replyId,
    String newText,
  ) async {
    // Optimistic Update
    final currentReplies = replyReplies[parentId] ?? [];
    final index = currentReplies.indexWhere((r) => r.id == replyId);
    if (index == -1) return;

    final oldReply = currentReplies[index];
    final updatedReply = oldReply.copyWith(replyText: newText);

    final newList = List<ReplyModel>.from(currentReplies);
    newList[index] = updatedReply;
    replyReplies[parentId] = newList;
    replyReplies.refresh();

    try {
      await postRepository.updateReply(postId, rootCommentId, replyId, newText);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logUpdatedReply,
        targetId: replyId,
        targetType: 'Reply',
        metadata: {
          'postId': postId,
          'rootCommentId': rootCommentId,
          'newText': newText,
        },
      );

      AppLoaders.successSnackBar(title: txt.success, message: txt.replyUpdated);
    } catch (e) {
      // Revert
      final revertList = List<ReplyModel>.from(replyReplies[parentId] ?? []);
      if (index < revertList.length) {
        revertList[index] = oldReply;
        replyReplies[parentId] = revertList;
      }
      replyReplies.refresh();
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: '${txt.failedToUpdate}: $e',
      );
    }
  }

  /// Initial fetch of posts
  Future<void> fetchPosts() async {
    try {
      isLoading.value = true;
      hasMorePosts = true;
      lastDocument = null;
      allPosts.clear();

      final result = await postRepository.fetchPosts(limit: 10);
      final newPosts = result.posts;
      lastDocument = result.lastDoc;

      if (newPosts.length < 10) {
        hasMorePosts = false;
      }

      allPosts.assignAll(newPosts);
      featuredPosts.assignAll(newPosts.where((p) => p.isFeatured).toList());
    } catch (e) {
      AppLoggerHelper.error('Error fetching posts: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Load more posts (Pagination)
  Future<void> loadMorePosts() async {
    if (isLoadingMore.value || !hasMorePosts || lastDocument == null) return;

    try {
      isLoadingMore.value = true;
      final result = await postRepository.fetchPosts(
        limit: 10,
        startAfter: lastDocument,
      );
      final newPosts = result.posts;
      lastDocument = result.lastDoc;

      if (newPosts.length < 10) {
        hasMorePosts = false;
      }

      if (newPosts.isNotEmpty) {
        allPosts.addAll(newPosts);
        featuredPosts.assignAll(allPosts.where((p) => p.isFeatured).toList());
      }
    } catch (e) {
      AppLoggerHelper.error('Error loading more posts: $e');
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Refresh posts
  Future<void> refreshPosts() async {
    await fetchPosts();
  }

  /// Sets up a real-time stream to listen for all posts.
  void streamAllPosts({int limit = 10}) {
    _allPostsSubscription?.cancel();

    _allPostsSubscription = postRepository
        .getAllPostsStream(limit: limit)
        .listen(
          (posts) {
            // Process newest posts from the stream
            // We iterate in reverse to maintain correct order when prepending
            for (var newPost in posts.reversed) {
              final index = allPosts.indexWhere((p) => p.id == newPost.id);
              if (index != -1) {
                // Update existing post data (counts, content, etc.)
                allPosts[index] = newPost;
              } else {
                // If it's a new post, prepend it to the list
                // Usually we only prepend if it's newer than our current latest
                if (allPosts.isEmpty ||
                    newPost.timestamp.isAfter(allPosts[0].timestamp)) {
                  allPosts.insert(0, newPost);
                }
              }
            }
            AppLoggerHelper.info(
              'All Posts Stream: ${posts.length} posts updated.',
            );
          },
          onError: (error) {
            AppLoggerHelper.error(
              'Error listening to all posts stream: $error',
            );
          },
        );
  }

  /// Sets up a real-time stream to listen for top posts.
  void streamTopPosts({int limit = 10}) {
    _topPostsSubscription?.cancel();

    _topPostsSubscription = postRepository
        .getTopPostsStream(limit: limit)
        .listen(
          (posts) {
            topPosts.assignAll(posts);
            AppLoggerHelper.info(
              'Top Posts Stream: ${posts.length} posts received.',
            );
          },
          onError: (error) {
            AppLoggerHelper.error(
              'Error listening to top posts stream: $error',
            );
          },
        );
  }

  /// Set creator filter
  void setCreatorFilter(String creatorId) {
    if (selectedCreatorId.value == creatorId) {
      selectedCreatorId.value = ''; // Toggle off
    } else {
      selectedCreatorId.value = creatorId;
    }
  }

  /// Clear creator filter
  void clearCreatorFilter() {
    selectedCreatorId.value = '';
  }

  /// Get filtered posts
  List<PostModel> getFilteredPosts() {
    if (selectedCreatorId.value.isEmpty) {
      return allPosts;
    }
    return allPosts.where((p) => p.userId == selectedCreatorId.value).toList();
  }

  /// Select a place for the post
  Future<void> selectPlace() async {
    try {
      final result = await Get.to(() => const PlacePickerScreen());
      if (result != null && result is PlaceModel) {
        selectedPlaceId.value = result.id;
        selectedPlaceName.value = result.title;
      }
    } catch (e) {
      AppLoggerHelper.error('Error selecting place: $e');
    }
  }

  // Available categories (Keys for localization)
  final List<String> availableCategories = [
    'tagFood',
    'tagService',
    'tagAmbiance',
    'tagValue',
    'tagCleanliness',
    'tagLocation',
    'tagStaff',
    'tagPrice',
    'tagWaitingTime',
    'tagParking',
    'tagAtmosphere',
    'tagFamilyFriendly',
    'tagKidsFriendly',
    'tagAccessibility',
    'tagWifi',
    'tagSeating',
    'tagQuality',
    'tagSustainability',
    'tagDecor',
    'tagHygiene',
    'tagSecurity',
    'tagSpeed',
  ];

  /// Get localized category name
  String getLocalizedCategory(String key) {
    switch (key) {
      case 'tagFood':
        return txt.tagFood;
      case 'tagService':
        return txt.tagService;
      case 'tagAmbiance':
        return txt.tagAmbiance;
      case 'tagValue':
        return txt.tagValue;
      case 'tagCleanliness':
        return txt.tagCleanliness;
      case 'tagLocation':
        return txt.tagLocation;
      case 'tagStaff':
        return txt.tagStaff;
      case 'tagPrice':
        return txt.tagPrice;
      case 'tagWaitingTime':
        return txt.tagWaitingTime;
      case 'tagParking':
        return txt.tagParking;
      case 'tagAtmosphere':
        return txt.tagAtmosphere;
      case 'tagFamilyFriendly':
        return txt.tagFamilyFriendly;
      case 'tagKidsFriendly':
        return txt.tagKidsFriendly;
      case 'tagAccessibility':
        return txt.tagAccessibility;
      case 'tagWifi':
        return txt.tagWifi;
      case 'tagSeating':
        return txt.tagSeating;
      case 'tagQuality':
        return txt.tagQuality;
      case 'tagSustainability':
        return txt.tagSustainability;
      case 'tagDecor':
        return txt.tagDecor;
      case 'tagHygiene':
        return txt.tagHygiene;
      case 'tagSecurity':
        return txt.tagSecurity;
      case 'tagSpeed':
        return txt.tagSpeed;
      default:
        return key;
    }
  }

  @override
  void onClose() {
    _allPostsSubscription?.cancel();
    _topPostsSubscription?.cancel();
    _singlePostSubscription?.cancel();
    for (var sub in _commentSubscriptions.values) {
      sub.cancel();
    }
    _commentSubscriptions.clear();
    scrollController.dispose(); // Dispose scroll controller
    titleController.dispose();
    contentController.dispose();
    commentController.dispose();
    replyController.dispose();
    super.onClose();
  }

  /// Pick images
  Future<void> pickImages() async {
    try {
      final List<XFile> images = await ImagePicker().pickMultiImage(
        imageQuality: 80,
      );

      if (images.isNotEmpty) {
        // Enforce dynamic image limit
        final int remainingSlots = maxImages - selectedImages.length;
        final List<XFile> imagesToProcess = images
            .take(remainingSlots)
            .toList();

        if (images.length > remainingSlots) {
          AppLoaders.warningSnackBar(
            // title: 'Image Limit',
            title: txt.imageLimitReached,
            // message: 'Maximum 10 images allowed. Only the first $remainingSlots were added.',
            message: txt.imageLimitMessage(remainingSlots),
          );
        }

        for (var image in imagesToProcess) {
          final croppedFile = await MediaEditorService.cropImage(
            File(image.path),
            Get.context!,
          );
          if (croppedFile != null) {
            selectedImages.add(croppedFile);
          }
        }
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        // title: 'Error picking images',
        title: txt.errorPickingImages,
        message: e.toString(),
      );
    }
  }

  /// Pick video
  Future<void> pickVideo() async {
    try {
      if (selectedVideos.length >= maxVideos) {
        AppLoaders.warningSnackBar(
          title: txt.limitReached,
          message: txt.videoLimitMessage(maxVideos),
        );
        return;
      }

      final XFile? video = await ImagePicker().pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5), // Basic Picker Limit
      );

      if (video != null) {
        // Integrate Video Cutter / Check Duration
        // Note: ImagePicker's maxDuration isn't always enforced by OS.
        // We could check actual duration here if needed using video_player or similar,
        // but for now relying on picker + server/compression checks.

        final result = await Get.to(
          () => VideoEditorScreen(file: File(video.path)),
        );

        if (result != null && result is Map<String, dynamic>) {
          final File? editedVideo = result['file'];
          if (editedVideo != null) {
            // Basic constraint check
            selectedVideos.add(editedVideo);
          }
        }
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        // title: 'Error picking video',
        title: txt.errorPickingVideo,
        message: e.toString(),
      );
    }
  }

  /// Remove image from selection
  void removeImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
    }
  }

  /// Remove video
  void removeVideo(int index) {
    if (index >= 0 && index < selectedVideos.length) {
      selectedVideos.removeAt(index);
    }
  }

  /// Toggle category selection
  void toggleCategory(String category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
  }

  /// Reset form
  void resetForm() {
    titleController.clear();
    contentController.clear();
    selectedImages.clear();
    selectedVideos.clear();
    rating.value = 0.0;
    selectedCategories.clear();
    selectedPlaceId.value = '';
    selectedPlaceName.value = '';
    recommendToFriends.value = false;
    anonymous.value = false;
  }

  /// Upload images to Supabase in parallel
  Future<List<String>> uploadImages(String postId) async {
    if (selectedImages.isEmpty) return [];
    final storageService = Get.put(AppSupabaseStorageService());
    final userId = userController.user.value.id;

    // Use Future.wait for parallel uploads
    final uploadTasks = selectedImages.map((image) async {
      // The uploadImageFile method adds image.name to the path.
      // So we just provide the base path.
      final path = 'Posts/Images/$userId/$postId';
      return await storageService.uploadImageFile(
        path,
        XFile(image.path),
        createUniqueName: true,
      );
    }).toList();

    final results = await Future.wait(uploadTasks);
    return results.where((url) => url.isNotEmpty).toList();
  }

  // Removed unused _uploadVideo helper

  /// Show users who liked the post
  void showLikesBottomSheet(PostModel post) {
    final context = Get.context;
    if (context == null) return;
    final dark = AppHelperFunctions.isDarkMode(context);

    showModalBottomSheet(
      context: context,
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
              // 'Liked by',
              txt.likedBy,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                  if (users.isEmpty) {
                    // return const Center(child: Text('No likes yet.'));
                    return Center(child: Text(txt.noLikesYet));
                  }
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

  /// Show post details bottom sheet
  void showPostDetails(
    BuildContext context,
    PostModel post, {
    bool scrollToComments = false,
  }) {
    // Load initial comments
    loadComments(post.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, _) {
            return PostDetailSheet(
              post: post,
              controller: this,
              scrollToComments: scrollToComments,
            );
          },
        );
      },
    );
  }

  void loadComments(String postId) {
    // Fetch initial comments
    fetchComments(postId);
  }
}
