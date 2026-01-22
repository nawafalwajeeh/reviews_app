import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/features/review/models/report_model.dart';
import 'package:reviews_app/utils/logging/logger.dart';

import '../place/place_repository.dart';

class ReportRepository extends GetxController {
  static ReportRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Save a new report to Firestore
  Future<void> saveReport(ReportModel report) async {
    try {
      await _db.collection('Reports').doc(report.id).set(report.toJson());
    } on FirebaseException catch (e) {
      throw e.message!;
    } on PlatformException catch (e) {
      throw e.message!;
    } catch (e) {
      AppLoggerHelper.error('Error saving report: $e');
      throw 'Something went wrong. Please try again';
    }
  }

  /// Check if user has already reported this content
  Future<bool> hasUserReported(String userId, String contentId) async {
    try {
      final query = await _db
          .collection('Reports')
          .where('ReporterId', isEqualTo: userId)
          .where('ReportedContentId', isEqualTo: contentId)
          .get();
      return query.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Increment report count on the content (Place, Post, Review)
  /// Returns the new report count
  Future<int> incrementReportCount(String collection, String docId) async {
    try {
      // Create a reference to the document
      final docRef = _db.collection(collection).doc(docId);

      // Run a transaction to ensure atomic update
      return await _db.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          throw 'Document does not exist';
        }

        // Get current count
        int currentCount = (snapshot.data()?['ReportCount'] ?? 0) as int;
        int newCount = currentCount + 1;

        // Check if we need to hide it (Threshold: 5)
        bool shouldHide = newCount >= 5;

        // Fetch user ID for notification (assuming 'UserId' or 'userId' field exists)
        String? ownerId =
            snapshot.data()?['UserId'] as String? ??
            snapshot.data()?['userId'] as String?;

        // Update
        transaction.update(docRef, {
          'ReportCount': newCount,
          if (shouldHide) 'IsHidden': true,
        });

        // Send System Notification on EVERY report
        if (ownerId != null && ownerId.isNotEmpty) {
          try {
            final notificationController = Get.find<NotificationController>();
            if (shouldHide) {
              await notificationController.sendNotification(
                toUserId: ownerId,
                title: 'Content Hidden / تم إخفاء المحتوى',
                body:
                    'Your content has been hidden due to multiple reports. Please review our community guidelines. / تم إخفاء محتواك بسبب بلاغات متعددة. يرجى مراجعة إرشادات المجتمع.',
                type: 'system_warning',
                targetId: docId,
                targetType: 'system_warning',
                senderName: 'System',
              );
            } else {
              await notificationController.sendNotification(
                toUserId: ownerId,
                title: 'Content Reported / تم تقديم بلاغ ضد محتواك',
                body:
                    'Your content has been reported by a community member and is under review. / تم تقديم بلاغ ضد محتواك من قبل عضو في المجتمع وهو قيد المراجعة.',
                type: 'system_warning',
                targetId: docId,
                targetType: 'system_warning',
                senderName: 'System',
              );
            }
          } catch (e) {
            AppLoggerHelper.error('Error sending report notification: $e');
          }
        }

        return newCount;
      });
    } catch (e) {
      AppLoggerHelper.error('Error incrementing report count: $e');
      throw 'Failed to update report count';
    }
  }

  /// Fetch all content that has been reported (ReportCount > 0)
  /// Returns a list of maps containing {type, id, data, reportCount}
  Future<List<Map<String, dynamic>>> fetchReportedContent() async {
    try {
      final List<Map<String, dynamic>> reportedItems = [];

      // 1. Fetch Reported Places
      final placesQuery = await _db
          .collection('Places')
          .where('ReportCount', isGreaterThan: 0)
          .orderBy('ReportCount', descending: true)
          .get();

      for (var doc in placesQuery.docs) {
        reportedItems.add({
          'type': 'Place',
          'id': doc.id,
          'data': doc.data(),
          'reportCount': doc.data()['ReportCount'] ?? 0,
          'isHidden': doc.data()['IsHidden'] ?? false,
        });
      }

      // 2. Fetch Reported Posts
      final postsQuery = await _db
          .collection('Posts')
          .where('ReportCount', isGreaterThan: 0)
          .orderBy('ReportCount', descending: true)
          .get();

      for (var doc in postsQuery.docs) {
        reportedItems.add({
          'type': 'Post',
          'id': doc.id,
          'data': doc.data(),
          'reportCount': doc.data()['ReportCount'] ?? 0,
          'isHidden': doc.data()['IsHidden'] ?? false,
        });
      }

      // Sort by report count descending
      reportedItems.sort(
        (a, b) => b['reportCount'].compareTo(a['reportCount']),
      );

      return reportedItems;
    } catch (e) {
      AppLoggerHelper.error('Error fetching reported content: $e');
      return [];
    }
  }

  /// Reset reports for a specific content (Unhide it and clear individual reports)
  Future<void> forgiveContent(String collection, String docId) async {
    try {
      final batch = _db.batch();

      // 1. Reset content stats
      batch.update(_db.collection(collection).doc(docId), {
        'ReportCount': 0,
        'IsHidden': false,
      });

      // 2. Delete individual report documents
      final reports = await _db
          .collection('Reports')
          .where('ReportedContentId', isEqualTo: docId)
          .get();

      for (var doc in reports.docs) {
        batch.delete(doc.reference);
      }

      // 3. Notify owner (Reports Rejected/Content Approved)
      final doc = await _db.collection(collection).doc(docId).get();
      final ownerId = doc.data()?['UserId'] ?? doc.data()?['userId'];

      await batch.commit();

      if (ownerId != null && ownerId.isNotEmpty) {
        try {
          final notificationController = Get.find<NotificationController>();
          await notificationController.sendNotification(
            toUserId: ownerId,
            title: 'Reports Cleared / تم مسح البلاغات',
            body:
                'Your content has been reviewed and approved. It is now visible to the community. / تمت مراجعة محتواك والموافقة عليه. هو الآن مرئي للمجتمع.',
            type: 'system_notification',
            senderName: 'Admin Team',
            targetId: docId,
            targetType: collection == 'Places' ? 'place' : 'post',
          );
        } catch (e) {
          AppLoggerHelper.error('Error sending forgiveness notification: $e');
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error forgiving content: $e');
      throw 'Failed to reset reports';
    }
  }

  /// Manually hide content
  Future<void> hideContent(String collection, String docId) async {
    try {
      await _db.collection(collection).doc(docId).update({'IsHidden': true});

      // Notify owner
      final doc = await _db.collection(collection).doc(docId).get();
      final ownerId = doc.data()?['UserId'] ?? doc.data()?['userId'];

      if (ownerId != null && ownerId.isNotEmpty) {
        try {
          final notificationController = Get.find<NotificationController>();
          await notificationController.sendNotification(
            toUserId: ownerId,
            title: 'Content Hidden / تم إخفاء المحتوى',
            body:
                'Your content has been hidden by an administrator. Please ensure it follows our guidelines. / تم إخفاء محتواك من قبل المسؤول. يرجى التأكد من اتباعه لإرشاداتنا.',
            type: 'system_warning',
            senderName: 'Admin Team',
            targetId: docId,
            targetType: collection == 'Places' ? 'place' : 'post',
          );
        } catch (e) {
          AppLoggerHelper.error('Error sending hide notification: $e');
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error hiding content: $e');
      throw 'Failed to hide content';
    }
  }

  /// Delete content permanently and optionally notify owner
  Future<void> deleteContent(
    String collection,
    String docId, {
    String? ownerId,
  }) async {
    try {
      await _db.collection(collection).doc(docId).delete();
      if (collection == 'Places') {
        final placeRepo = Get.put(PlaceRepository());
        final place = await placeRepo.getPlaceById(docId);
        if (place != null) {
          await placeRepo.deletePlace(place);
        }
      } else if (collection == 'Posts') {
        final postRepo = Get.put(PostRepository());
        final post = await postRepo.getPostById(docId);
        if (post != null) {
          await postRepo.deletePost(post.id);
        }
      }

      // Notify owner if provided
      if (ownerId != null && ownerId.isNotEmpty) {
        try {
          final notificationController = Get.put(NotificationController());
          await notificationController.sendNotification(
            toUserId: ownerId,
            title: 'Content Removed / تمت إزالة المحتوى',
            body:
                'Your content has been removed for violating our community guidelines. / تمت إزالة محتواك لانتهاكه إرشادات المجتمع.',
            type: 'system_removal',
            senderName: 'Admin Team',
            targetId: '',
            targetType: '',
          );
        } catch (e) {
          AppLoggerHelper.error('Error notifying user of deletion: $e');
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error deleting content: $e');
      throw 'Failed to delete content';
    }
  }

  /// Send a warning notification to a user
  Future<void> sendWarning(String userId, String message) async {
    try {
      final notificationController = Get.put(NotificationController());
      await notificationController.sendNotification(
        toUserId: userId,
        title: 'Content Warning / تحذير المحتوى',
        body: message,
        type: 'admin_warning',
        senderName: 'Admin Team',
        targetId: '',
        targetType: '',
      );
    } catch (e) {
      AppLoggerHelper.error('Error sending warning: $e');
      throw 'Failed to send warning';
    }
  }

  /// Migration method to ensure all documents in 'Places' collection
  /// have the 'ReportCount' field (and optionally 'IsHidden').
  /// This is needed because Firestore queries like .where('ReportCount', isGreaterThan: 0)
  /// will ignore documents that don't have the field at all.
  Future<void> migrateReportFields() async {
    try {
      AppLoggerHelper.info('Starting migration for Places report fields...');

      // 1. Get all documents from the Places collection
      final snapshot = await _db.collection('Places').get();
      int updatedCount = 0;

      // 2. Process in batches of 500 (Firestore limit)
      WriteBatch batch = _db.batch();
      int operationCount = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // Check if field is missing
        if (!data.containsKey('ReportCount')) {
          batch.update(doc.reference, {
            'ReportCount': 0,
            if (!data.containsKey('IsHidden')) 'IsHidden': false,
          });

          updatedCount++;
          operationCount++;

          // Commit batch if it reaches 500
          if (operationCount >= 500) {
            await batch.commit();
            batch = _db.batch();
            operationCount = 0;
          }
        }
      }

      // Commit remaining operations
      if (operationCount > 0) {
        await batch.commit();
      }

      AppLoggerHelper.info(
        'Migration completed. Updated $updatedCount places.',
      );
    } catch (e) {
      AppLoggerHelper.error('Migration failed: $e');
      throw 'Field migration failed. Check logs.';
    }
  }
}
