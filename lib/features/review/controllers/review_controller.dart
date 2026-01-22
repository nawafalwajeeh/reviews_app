import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/review/review_repository.dart'
    show ReviewRepository;
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';

import '../../../data/repositories/authentication/authentication_repository.dart';
import '../../../data/repositories/place/place_repository.dart';
import '../../../localization/app_localizations.dart';
import '../../review/models/place_model.dart';
import '../../../utils/constants/enums.dart';
import '../../../utils/helpers/network_manager.dart';
import '../../../utils/popups/full_screen_loader.dart';
import '../../../utils/popups/loaders.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import '../models/question_answer_model.dart';
import '../models/reply_model.dart';
import '../models/review_model.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';

class ReviewController extends GetxController {
  final String placeId;
  final String? placeOwnerId;
  final String? placeName;
  ReviewController({required this.placeId, this.placeOwnerId, this.placeName});

  static ReviewController get instance => Get.find();

  final _authRepo = AuthenticationRepository.instance;
  final reviewRepo = Get.put(ReviewRepository());
  final _placeRepo = PlaceRepository.instance;

  // Non-reactive controller for input field
  final reviewTextController = TextEditingController();
  final replyTextController = TextEditingController();

  final RxMap<String, QuestionAnswer> questionAnswers =
      <String, QuestionAnswer>{}.obs;

  // Reactive states for UI updates
  final rating = 0.0.obs;
  final originalRating =
      0.0.obs; // NEW: Stores the rating before editing starts
  final isLoading = false.obs;
  final existingReviewId = ''.obs;
  final isEditing = false.obs; // Start as false, will be set properly

  // reply/edit targets
  final replyingTo = Rxn<ReplyModel>();
  final editingReply = Rxn<ReplyModel>();

  final formKey = GlobalKey<FormState>();
  String get currentUserId => _authRepo.getUserID;

  // REACTIVE VARIABLES FOR RATING UPDATES
  final currentPlaceRating = 0.0.obs;
  final currentPlaceRatingDistribution = <String, int>{}.obs;
  final currentPlaceReviewsCount = 0.obs;

  // Pagination for Reviews
  final RxList<ReviewModel> placeReviews = <ReviewModel>[].obs;
  final RxBool isFetchingReviews = false.obs;
  final RxBool isLoadingMoreReviews = false.obs;
  DocumentSnapshot? _lastReviewDoc;
  final RxBool hasMoreReviews = true.obs;
  StreamSubscription<List<ReviewModel>>? _reviewsSubscription;
  StreamSubscription<PlaceModel>? _placeSubscription;

  @override
  void onInit() {
    super.onInit();
    // Fetch and initialize state
    fetchExistingReview();
    _initializeRatingData();
    // Use real-time stream for place reviews
    streamPlaceReviews(placeId);
  }

  void setQuestionAnswer(
    String questionId,
    String question,
    QuestionType type,
    dynamic answer,
  ) {
    questionAnswers[questionId] = QuestionAnswer(
      questionId: questionId,
      question: question,
      type: type,
      answer: answer,
    );
  }

  dynamic getQuestionAnswer(String questionId) {
    return questionAnswers[questionId]?.answer;
  }

  Future<void> fetchExistingReview() async {
    final userId = _authRepo.getUserID;

    if (userId.isEmpty) return;
    try {
      final existing = await reviewRepo.getExistingReview(userId, placeId);
      if (existing != null) {
        // Update reactive states
        existingReviewId.value = existing.id;
        rating.value = existing.rating;
        originalRating.value =
            existing.rating; // CRITICAL: Store the original rating
        isEditing.value = false; // Start in read-only mode when review exists
        // Update non-reactive controller text
        reviewTextController.text = existing.reviewText;
        // Load existing question answers
        questionAnswers.clear();
        for (final qa in existing.questionAnswers) {
          questionAnswers[qa.questionId] = qa;
        }
      } else {
        // Reset states for a new review
        existingReviewId.value = '';
        isEditing.value = true; // Enable editing for new reviews
        rating.value = 0.0;
        originalRating.value = 0.0;
        reviewTextController.clear();
        questionAnswers.clear();
      }

      // CRUCIAL FIX: Call update() here to refresh the entire GetBuilder/GetX tree,
      // ensuring the TextFormField picks up the initial/updated text.
      update();
    } catch (e) {
      AppLoaders.warningSnackBar(
        // title: 'Oh Snap!',
        title: txt.ohSnap,
        // message: 'Error fetching existing review: $e',
        message: txt.errorLoadingReviews,
      );
    }
  }

  void enableEditing() {
    isEditing.value = true;
    update(); // Important: notify listeners
  }

  void setRating(double newRating) {
    // Allow rating changes when editing OR when creating new review
    if (isEditing.value || existingReviewId.value.isEmpty) {
      rating.value = newRating;
    }
  }

  Future<void> submitReview() async {
    final userId = _authRepo.getUserID;
    try {
      if (AuthenticationRepository.instance.isGuestUser) {
        AppGuestInterceptor.showSignInPrompt();
        return;
      }

      // Start Loading
      isLoading.value = true;
      AppFullScreenLoader.openLoadingDialog(
        // 'Submitting Review...',
        txt.submittingReview,
        AppImages.docerAnimation,
      );

      // Check Internet Connectivity
      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // 1. Validation Check
      if (!formKey.currentState!.validate()) return;
      if (rating.value == 0.0) {
        AppLoaders.warningSnackBar(
          // title: 'Rating Required',
          title: txt.ratingRequired,
          // message: 'Please select a star rating for your experience.',
          message: txt.pleaseSelectStarRating,
        );
        AppFullScreenLoader.stopLoading();
        return;
      }

      final newRating = rating.value;
      final oldRating = originalRating.value;

      final userName = UserController.instance.user.value.fullName;
      final userAvatar = UserController.instance.user.value.profilePicture;

      // 3. Create ReviewModel
      final reviewToSubmit = ReviewModel(
        id: existingReviewId.value,
        placeId: placeId,
        userId: userId,
        userName: userName,
        userAvatar: userAvatar,
        rating: newRating,
        reviewText: reviewTextController.text.trim(),
        timestamp: DateTime.now(),
        questionAnswers: questionAnswers.values.toList(),
        placeOwnerId: placeOwnerId ?? '',
        placeName: placeName ?? '',
      );

      // 4. Submit or Update
      bool isUpdating = existingReviewId.value.isNotEmpty;

      if (isUpdating) {
        // A. Update the review document
        await reviewRepo.updateReview(reviewToSubmit);

        // B. Update the Place's statistics if the rating has changed
        if (newRating.round() != oldRating.round()) {
          await _placeRepo.updateRatingChange(
            placeId: placeId,
            oldRating: oldRating.round(),
            newRating: newRating.round(),
          );
        }

        // Pro Logging
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logUpdatedReview,
          targetId: placeId,
          targetType: 'Place',
          metadata: {'rating': newRating, 'review': reviewToSubmit.reviewText},
        );
      } else {
        // A. Add the review document
        await reviewRepo.addReview(reviewToSubmit);

        // B. Update the Place's statistics for a NEW review
        await _placeRepo.updatePlaceRatingStatistics(placeId, newRating);

        // Pro Logging
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logSubmittedReview,
          targetId: placeId,
          targetType: 'Place',
          metadata: {'rating': newRating, 'review': reviewToSubmit.reviewText},
        );
      }

      // 5. Success feedback
      AppLoaders.successSnackBar(
        // title: isUpdating ? 'Update Success!' : 'Submission Success!',
        title: isUpdating ? txt.updateSuccess : txt.submissionSuccess,
        message: isUpdating
            // ? 'Your review has been successfully updated.'
            // : 'Your review has been submitted.',
            ? txt.reviewUpdatedSuccess
            : txt.reviewSubmittedSuccess,
      );
      await _refreshRatingData();

      // 6. Transition back to read-only view after successful submission/update
      await fetchExistingReview(); // Refetch to reset state, update ID (for new review), and update originalRating
      await NotificationController.instance.sendNewReviewNotification(
        placeOwnerId: placeOwnerId ?? '',
        placeId: placeId,
        placeName: placeName ?? '',
        rating: newRating,
        reviewText: reviewTextController.text.trim(),
      );
      update(); // Refresh UI
    } catch (e) {
      AppLoaders.errorSnackBar(
        // title: 'Submission Failed',
        title: txt.submissionFailed,
        message: e.toString(),
      );
    } finally {
      isLoading.value = false;
      AppFullScreenLoader.stopLoading();
    }
  }

  Future<void> _initializeRatingData() async {
    try {
      final place = await PlaceController.instance.placeRepository.getPlaceById(
        placeId,
      );
      if (place != null) {
        currentPlaceRating.value = place.averageRating;
        currentPlaceRatingDistribution.value = place.ratingDistribution;
        currentPlaceReviewsCount.value = place.reviewsCount;
      }
    } catch (e) {
      AppLoggerHelper.error('Error initializing rating data: $e');
    }
  }

  Future<void> _refreshRatingData() async {
    try {
      final place = await PlaceController.instance.placeRepository.getPlaceById(
        placeId,
      );
      if (place != null) {
        // Update PlaceController so all lists (Home, Search, etc) sync instantly
        PlaceController.instance.updateLocalPlace(place);

        currentPlaceRating.value = place.averageRating;
        currentPlaceRatingDistribution.value = place.ratingDistribution;
        currentPlaceReviewsCount.value = place.reviewsCount;

        // This will update the GetBuilder
        update();
      }
    } catch (e) {
      AppLoggerHelper.error('Error refreshing rating data: $e');
    }
  }

  // NEW: Submit review with questions
  Future<void> submitReviewWithQuestions() async {
    try {
      // Validate mandatory rating
      if (rating.value == 0.0) {
        AppLoaders.warningSnackBar(
          // title: 'Rating Required',
          title: txt.ratingRequired,
          // message: 'Please select a star rating for your experience.',
          message: txt.pleaseSelectStarRating,
        );
        return;
      }

      // Validate mandatory review text
      // if (reviewTextController.text.trim().isEmpty) {
      //   AppLoaders.warningSnackBar(
      //     title: 'Review Required',
      //     message: 'Please write your review text.',
      //   );
      //   return;
      // }

      // Validate required custom questions
      final place = await PlaceController.instance.placeRepository.getPlaceById(
        placeId,
      );
      if (place != null && place.customQuestions != null) {
        for (final question in place.customQuestions!) {
          if (question.isRequired &&
              !questionAnswers.containsKey(question.id)) {
            AppLoaders.warningSnackBar(
              // title: 'Answer Required',
              title: txt.answerRequired,
              // message:
              //     'Please answer the required question: ${question.question}',
              message: txt.pleaseAnswerRequiredQuestion(question.question),
            );
            return;
          }
        }
      }

      // Proceed with submission
      await submitReview();
    } catch (e) {
      AppLoaders.errorSnackBar(
        // title: 'Submission Failed',
        title: txt.submissionFailed,
        message: e.toString(),
      );
    }
  }

  Future<void> deleteReview() async {
    try {
      if (existingReviewId.value.isEmpty) return;

      isLoading.value = true;

      // Show loading dialog
      AppFullScreenLoader.openLoadingDialog(
        // 'Deleting Review...',
        txt.deletingReview,
        AppImages.docerAnimation,
      );

      // Before deleting the review, we must decrement the distribution count
      // in the Place document.
      await _placeRepo.removeReviewRating(placeId, rating.value.round());

      await reviewRepo.deleteReview(existingReviewId.value);
      // ADD THIS LINE: Refresh rating data after deletion
      await _refreshRatingData();
      // Reset state
      existingReviewId.value = '';
      rating.value = 0.0;
      originalRating.value = 0.0;
      reviewTextController.clear();
      isEditing.value = true; // Enable editing after deletion

      AppFullScreenLoader.stopLoading();
      AppLoaders.successSnackBar(
        // title: 'Success!',
        title: txt.success,
        // message: 'Review deleted successfully.',
        message: txt.reviewDeletedSuccess,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logDeletedReview,
        targetId: placeId,
        targetType: 'Place',
      );

      update(); // Refresh the UI
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      // AppLoaders.errorSnackBar(title: 'Delete Failed', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.deleteFailed, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Helper method to check if text field should be enabled
  bool get isTextFieldEnabled {
    return isEditing.value || existingReviewId.value.isEmpty;
  }

  // Helper method to check if rating should be enabled
  bool get isRatingEnabled {
    return isEditing.value || existingReviewId.value.isEmpty;
  }

  /// Toggle like on a review (Optimistic)
  Future<void> toggleReviewLike(ReviewModel review) async {
    final userId = _authRepo.getUserID;
    if (userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
      AppGuestInterceptor.showSignInPrompt();
      return;
    }

    // 1. Prepare Optimistic Update
    final isLiked = review.likes.contains(userId);
    final List<String> newLikes = List.from(review.likes);
    if (isLiked) {
      newLikes.remove(userId);
    } else {
      newLikes.add(userId);
    }

    final updatedReview = review.copyWith(likes: newLikes);

    // 2. Apply Local Update Immediately (to placeReviews list)
    final index = placeReviews.indexWhere((r) => r.id == review.id);
    if (index != -1) {
      placeReviews[index] = updatedReview;
    } else {
      // If not in the list (rare?), we can't update UI easily
    }

    try {
      // 3. Server Call
      await reviewRepo.toggleReviewLike(review.id, userId);

      // 4. Send notification if liking (not unliking)
      if (!isLiked) {
        // Don't wait for notification to keep UI responsive?
        // Actually await is fine as it's background mostly
        await NotificationController.instance.sendReviewLikedNotification(
          reviewAuthorId: review.userId,
          reviewId: review.id,
          placeId: review.placeId,
          likeCount: newLikes.length,
        );

        // Pro Logging
        AppAuditService.instance.logAction(
          type: ActivityLogType.engagement,
          description: txt.logLikedReview,
          targetId: review.id,
          targetType: 'Review',
        );
      }

      // No need to refresh data from server if optimistic was successful
      // Unless we want to ensure consistency
    } catch (e) {
      AppLoggerHelper.error('Error toggling review like: $e');

      // 5. Revert on Failure
      if (index != -1) {
        placeReviews[index] = review; // Revert to original
      }

      // AppLoaders.errorSnackBar(
      //   title: txt.error,
      //   // message: 'Failed to like review',
      //   message: txt.error,
      // );
      AppLoggerHelper.error('Failed to like review');
    }
  }

  /// Add a reply to a review (Optimistic)
  Future<void> addReplyToReview(ReviewModel review, String replyText) async {
    final userId = _authRepo.getUserID;
    if (userId.isEmpty || AuthenticationRepository.instance.isGuestUser) {
      AppGuestInterceptor.showSignInPrompt();
      return;
    }

    final userName = UserController.instance.user.value.fullName;
    final userAvatar = UserController.instance.user.value.profilePicture;

    // 1. Prepare Local Reply
    final reply = ReplyModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Temp ID
      userId: userId,
      userName: userName,
      userAvatar: userAvatar,
      replyText: replyText,
      timestamp: DateTime.now(),
    );

    // 2. Prepare Optimistic Update
    final index = placeReviews.indexWhere((r) => r.id == review.id);
    if (index != -1) {
      final updatedReview = review.copyWith(
        replies: [...review.replies, reply],
      );
      placeReviews[index] = updatedReview;
    }

    try {
      // 3. Server Call
      await reviewRepo.addReplyToReview(review.id, reply);

      // 4. Send notification
      await NotificationController.instance.sendReviewReplyNotification(
        reviewAuthorId: review.userId,
        reviewId: review.id,
        placeId: review.placeId,
        replyText: replyText,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: txt.logRepliedToReview,
        targetId: review.id,
        targetType: 'Review',
        metadata: {'reply': replyText},
      );

      // 5. Increment Review Count on Place (Optimistic? handled in background/server usually)
      await _placeRepo.incrementReviewCount(review.placeId);

      // update(); // rx list handles UI update
    } catch (e) {
      AppLoggerHelper.error('Error adding reply: $e');

      // 6. Revert
      if (index != -1) {
        placeReviews[index] = review; // Revert to original review without reply
      }

      // throw Exception('Failed to add reply');
      throw Exception(txt.failedToAddReply);
    }
  }

  /// -- Fetch Place Reviews (Page 1)
  Future<void> fetchPlaceReviews() async {
    try {
      isFetchingReviews.value = true;
      hasMoreReviews.value = true;
      _lastReviewDoc = null;
      placeReviews.clear();

      final result = await _placeRepo.fetchReviewsPaginated(
        placeId: placeId,
        limit: 10,
      );

      final reviews = result.reviews;
      _lastReviewDoc = result.lastDoc;

      placeReviews.assignAll(reviews);

      if (reviews.length < 10) {
        hasMoreReviews.value = false;
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching reviews: $e');
    } finally {
      isFetchingReviews.value = false;
    }
  }

  /// -- Load More Place Reviews (Pagination)
  Future<void> loadMorePlaceReviews() async {
    if (isLoadingMoreReviews.value || !hasMoreReviews.value) return;

    try {
      isLoadingMoreReviews.value = true;

      final result = await _placeRepo.fetchReviewsPaginated(
        placeId: placeId,
        limit: 10,
        startAfter: _lastReviewDoc,
      );

      final newReviews = result.reviews;
      _lastReviewDoc = result.lastDoc;

      if (newReviews.isEmpty) {
        hasMoreReviews.value = false;
      } else {
        placeReviews.addAll(newReviews);
        if (newReviews.length < 10) {
          hasMoreReviews.value = false;
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error loading more reviews: $e');
    } finally {
      isLoadingMoreReviews.value = false;
    }
  }

  /// -- Stream Place Reviews (Real-time)
  void streamPlaceReviews(String placeId) {
    try {
      _reviewsSubscription?.cancel();
      isFetchingReviews.value = true;

      _reviewsSubscription = reviewRepo.streamReviewsForPlace(placeId).listen((
        reviews,
      ) {
        // Handle merging for pagination?
        // For a high-end feel, we usually stream the first page or use the stream as the primary source.
        // If we are paginating, merging is trickier.
        // For simplicity and correctness in a "review" context, we often just update the visible list.
        if (placeReviews.isEmpty || _lastReviewDoc == null) {
          placeReviews.assignAll(reviews);
          if (reviews.length < 10) {
            hasMoreReviews.value = false;
          }
        } else {
          // If we already have paginated data, we intelligently merge the stream updates.
          // This keeps any newly added reviews at the top while preserving older paginated ones.
          for (var newReview in reviews) {
            final index = placeReviews.indexWhere((r) => r.id == newReview.id);
            if (index != -1) {
              placeReviews[index] = newReview;
            } else {
              // Only insert if it's newer than our newest review or if we just want it at top
              placeReviews.insert(0, newReview);
            }
          }
        }
        isFetchingReviews.value = false;
      });

      // Also stream the Place document to keep ratings/counts real-time
      _placeSubscription?.cancel();
      _placeSubscription = _placeRepo.streamSinglePlace(placeId).listen((
        place,
      ) {
        currentPlaceRating.value = place.averageRating;
        currentPlaceRatingDistribution.value = place.ratingDistribution;
        currentPlaceReviewsCount.value = place.reviewsCount;
        update(); // Refresh GetBuilder
      });
    } catch (e) {
      AppLoggerHelper.error('Error streaming place reviews: $e');
      isFetchingReviews.value = false;
    }
  }

  @override
  void onClose() {
    _reviewsSubscription?.cancel();
    _placeSubscription?.cancel();
    super.onClose();
  }
}
