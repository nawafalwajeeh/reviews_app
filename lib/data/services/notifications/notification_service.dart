// utils/notification_service.dart

import 'package:get/get.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../features/review/controllers/notification_controller.dart';

class NotificationService {
  static Future<void> sendNewReviewNotification({
    required String placeOwnerId,
    required String reviewerId,
    required String reviewerName,
    required String reviewerAvatar,
    required String placeId,
    required String placeName,
    required double rating,
    required String reviewText,
  }) async {
    try {
      final txt = AppLocalizations.of(Get.context!);
      await NotificationController.instance.sendNotification(
        toUserId: placeOwnerId,
        type: 'new_review',
        title: txt.notificationTitleNewReview,
        body: txt.notificationBodyNewReview(reviewerName, placeName, reviewText),
        senderName: reviewerName,
        senderAvatar: reviewerAvatar,
        targetId: placeId,
        targetType: 'place',
        extraData: {
          'senderId': reviewerId,
          'placeId': placeId,
          'placeName': placeName,
          'rating': rating.toString(),
          'reviewText': reviewText,
        },
      );
    } catch (e) {
      print('Error sending new review notification: $e');
    }
  }

  static Future<void> sendReviewLikedNotification({
    required String reviewAuthorId,
    required String likerId,
    required String likerName,
    required String likerAvatar,
    required String reviewId,
    required String placeId,
    required int likeCount,
  }) async {
    try {
      final txt = AppLocalizations.of(Get.context!);
      await NotificationController.instance.sendNotification(
        toUserId: reviewAuthorId,
        type: 'review_liked',
        title: txt.notificationTitleReviewLiked,
        body: txt.notificationBodyReviewLiked(likerName, ''),
        senderName: likerName,
        senderAvatar: likerAvatar,
        targetId: reviewId,
        targetType: 'review',
        extraData: {
          'senderId': likerId,
          'placeId': placeId,
          'reviewId': reviewId,
          'likeCount': likeCount.toString(),
        },
      );
    } catch (e) {
      print('Error sending review liked notification: $e');
    }
  }

  static Future<void> sendNewCommentNotification({
    required String reviewAuthorId,
    required String commenterId,
    required String commenterName,
    required String commenterAvatar,
    required String reviewId,
    required String placeId,
    required String commentId,
    required String commentText,
  }) async {
    try {
      final txt = AppLocalizations.of(Get.context!);
      await NotificationController.instance.sendNotification(
        toUserId: reviewAuthorId,
        type: 'new_comment',
        title: txt.notificationTitleNewCommentOnReview,
        body: txt.notificationBodyNewCommentOnReview(commenterName, commentText),
        senderName: commenterName,
        senderAvatar: commenterAvatar,
        targetId: reviewId,
        targetType: 'review',
        extraData: {
          'senderId': commenterId,
          'placeId': placeId,
          'reviewId': reviewId,
          'commentId': commentId,
          'commentText': commentText,
        },
      );
    } catch (e) {
      print('Error sending new comment notification: $e');
    }
  }

  static Future<void> sendCommentReplyNotification({
    required String parentCommentAuthorId,
    required String replierId,
    required String replierName,
    required String replierAvatar,
    required String commentId,
    required String parentCommentId,
    required String placeId,
    required String replyText,
  }) async {
    try {
      final txt = AppLocalizations.of(Get.context!);
      await NotificationController.instance.sendNotification(
        toUserId: parentCommentAuthorId,
        type: 'comment_replied',
        title: txt.notificationTitleReply,
        body: txt.notificationBodyReply(replierName, replyText),
        senderName: replierName,
        senderAvatar: replierAvatar,
        targetId: parentCommentId,
        targetType: 'comment',
        extraData: {
          'senderId': replierId,
          'placeId': placeId,
          'commentId': commentId,
          'parentCommentId': parentCommentId,
          'replyText': replyText,
        },
      );
    } catch (e) {
      print('Error sending comment reply notification: $e');
    }
  }

  static Future<void> sendNewFollowerNotification({
    required String followedUserId,
    required String followerId,
    required String followerName,
    required String followerAvatar,
  }) async {
    try {
      final txt = AppLocalizations.of(Get.context!);
      await NotificationController.instance.sendNotification(
        toUserId: followedUserId,
        type: 'new_follower',
        title: txt.notificationTitleNewFollower,
        body: txt.notificationBodyNewFollower(followerName),
        senderName: followerName,
        senderAvatar: followerAvatar,
        targetId: followerId,
        targetType: 'user',
        extraData: {'senderId': followerId},
      );
    } catch (e) {
      print('Error sending new follower notification: $e');
    }
  }

  static Future<void> sendPlaceFeaturedNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
  }) async {
    try {
      await NotificationController.instance.sendPlaceFeaturedNotification(
        placeOwnerId: placeOwnerId,
        placeId: placeId,
        placeName: placeName,
      );
    } catch (e) {
      print('Error sending place featured notification: $e');
    }
  }

  static Future<void> sendPlaceLikedNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
  }) async {
    try {
      await NotificationController.instance.sendPlaceLikedNotification(
        placeOwnerId: placeOwnerId,
        placeId: placeId,
        placeName: placeName,
      );
    } catch (e) {
      print('Error sending place liked notification: $e');
    }
  }

  static Future<void> sendPlaceCommentNotification({
    required String placeOwnerId,
    required String placeId,
    required String placeName,
    required String commentId,
    required String commentText,
  }) async {
    try {
      await NotificationController.instance.sendPlaceCommentNotification(
        placeOwnerId: placeOwnerId,
        placeId: placeId,
        placeName: placeName,
        commentId: commentId,
        commentText: commentText,
      );
    } catch (e) {
      print('Error sending place comment notification: $e');
    }
  }

  static Future<void> sendCommentLikedNotification({
    required String commentAuthorId,
    required String placeId,
    required String commentId,
    required String commentText,
  }) async {
    try {
      await NotificationController.instance.sendCommentLikedNotification(
        commentAuthorId: commentAuthorId,
        placeId: placeId,
        commentId: commentId,
        commentText: commentText,
      );
    } catch (e) {
      print('Error sending comment liked notification: $e');
    }
  }
}
