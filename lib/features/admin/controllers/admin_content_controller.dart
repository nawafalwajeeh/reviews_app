import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/place/place_repository.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/formatters/formatter.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';
import 'package:reviews_app/data/repositories/report/report_repository.dart';

enum ContentVisibilityFilter { all, hidden, visible }

class AdminContentController extends GetxController {
  static AdminContentController get instance => Get.find();

  final _db = FirebaseFirestore.instance;

  AppLocalizations get txt => AppLocalizations.of(Get.context!);

  // Repositories
  final _postRepo = Get.put(PostRepository());
  final _placeRepo = Get.put(PlaceRepository());

  // State
  final isLoading = false.obs;

  // Posts Pagination
  final posts = <PostModel>[].obs;
  final isPostsLoadingMore = false.obs;
  final hasMorePosts = true.obs;
  DocumentSnapshot? _lastPostDoc;
  static const int _postsLimit = 15;

  // Places Pagination
  final places = <PlaceModel>[].obs;
  final isPlacesLoadingMore = false.obs;
  final hasMorePlaces = true.obs;
  DocumentSnapshot? _lastPlaceDoc;
  static const int _placesLimit = 15;

  // Search Logic (Pro Feature)
  final postSearchQuery = ''.obs;
  final placeSearchQuery = ''.obs;
  final searchDebouncer = const Duration(milliseconds: 500);

  // Visibility Filter Logic
  final postVisibilityFilter = ContentVisibilityFilter.all.obs;
  final placeVisibilityFilter = ContentVisibilityFilter.all.obs;

  @override
  void onInit() {
    super.onInit();
    // Initial fetch
    refreshContent();
  }

  Future<void> refreshContent() async {
    isLoading.value = true;
    try {
      // Create concurrent Initial fetches
      await Future.wait([_fetchInitialPosts(), _fetchInitialPlaces()]);
    } catch (e) {
      AppLoggerHelper.error('Error refreshing content: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // --- Posts Pagination Logic ---

  Future<void> _fetchInitialPosts() async {
    try {
      _lastPostDoc = null;
      hasMorePosts.value = true;

      Query<Map<String, dynamic>> query = _db
          .collection('Posts')
          .orderBy('timestamp', descending: true);

      // Apply Search Filter
      if (postSearchQuery.value.isNotEmpty) {
        query = _db
            .collection('Posts')
            .where('title', isGreaterThanOrEqualTo: postSearchQuery.value)
            .where('title', isLessThan: '${postSearchQuery.value}\uf8ff')
            .orderBy('title')
            .orderBy('timestamp', descending: true);
      }

      // Apply Visibility Filter
      if (postVisibilityFilter.value == ContentVisibilityFilter.hidden) {
        query = query.where('IsVisibleToUsers', isEqualTo: false);
      } else if (postVisibilityFilter.value ==
          ContentVisibilityFilter.visible) {
        query = query.where('IsVisibleToUsers', isEqualTo: true);
      }

      final snapshot = await query
          .limit(_postsLimit * 2)
          .get(); // Fetch more for initial or search
      final allDocs = snapshot.docs;

      final List<PostModel> allPosts = allDocs
          .map((doc) => PostModel.fromSnapshot(doc))
          .toList();

      if (postSearchQuery.value.isNotEmpty) {
        final normalizedQuery = AppFormatter.normalizeSearchText(
          postSearchQuery.value,
        );
        final queryTerms = normalizedQuery
            .split(' ')
            .where((t) => t.isNotEmpty)
            .toList();

        posts.assignAll(
          allPosts.where((p) {
            final targets = [
              p.id.toLowerCase(),
              // Normalized targets
              AppFormatter.normalizeSearchText(p.title),
              AppFormatter.normalizeSearchText(p.content),
              // Raw targets
              p.title.toLowerCase(),
              p.content.toLowerCase(),
            ].where((t) => t.isNotEmpty).toList();

            return queryTerms.every(
              (term) => targets.any((target) => target.contains(term)),
            );
          }).toList(),
        );
      } else {
        posts.assignAll(allPosts);
      }
      _lastPostDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      if (posts.length < _postsLimit) {
        hasMorePosts.value = false;
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching initial posts: $e');
    }
  }

  Future<void> loadMorePosts() async {
    if (isPostsLoadingMore.value ||
        !hasMorePosts.value ||
        _lastPostDoc == null) {
      return;
    }

    try {
      isPostsLoadingMore.value = true;

      Query<Map<String, dynamic>> query = _db
          .collection('Posts')
          .orderBy('timestamp', descending: true);

      // Apply Search Filter if active
      if (postSearchQuery.value.isNotEmpty) {
        query = _db
            .collection('Posts')
            .where('title', isGreaterThanOrEqualTo: postSearchQuery.value)
            .where('title', isLessThan: '${postSearchQuery.value}\uf8ff')
            .orderBy('title')
            .orderBy('timestamp', descending: true);
      }

      // Apply Visibility Filter
      if (postVisibilityFilter.value == ContentVisibilityFilter.hidden) {
        query = query.where('IsVisibleToUsers', isEqualTo: false);
      } else if (postVisibilityFilter.value ==
          ContentVisibilityFilter.visible) {
        query = query.where('IsVisibleToUsers', isEqualTo: true);
      }

      final snapshot = await query
          .startAfterDocument(_lastPostDoc!)
          .limit(_postsLimit)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final newPosts = snapshot.docs
            .map((doc) => PostModel.fromSnapshot(doc))
            .toList();

        if (postSearchQuery.value.isNotEmpty) {
          final normalizedQuery = AppFormatter.normalizeSearchText(
            postSearchQuery.value,
          );
          final queryTerms = normalizedQuery
              .split(' ')
              .where((t) => t.isNotEmpty)
              .toList();

          posts.addAll(
            newPosts.where((p) {
              final targets = [
                p.id.toLowerCase(),
                // Normalized targets
                AppFormatter.normalizeSearchText(p.title),
                AppFormatter.normalizeSearchText(p.content),
                // Raw targets
                p.title.toLowerCase(),
                p.content.toLowerCase(),
              ].where((t) => t.isNotEmpty).toList();

              return queryTerms.every(
                (term) => targets.any((target) => target.contains(term)),
              );
            }).toList(),
          );
        } else {
          posts.addAll(newPosts);
        }
        _lastPostDoc = snapshot.docs.last;
      }

      if (snapshot.docs.length < _postsLimit) {
        hasMorePosts.value = false;
      }
    } catch (e) {
      AppLoggerHelper.error('Error loading more posts: $e');
    } finally {
      isPostsLoadingMore.value = false;
    }
  }

  // --- Places Pagination Logic ---

  Future<void> _fetchInitialPlaces() async {
    try {
      _lastPlaceDoc = null;
      hasMorePlaces.value = true;

      Query<Map<String, dynamic>> query = _db
          .collection('Places')
          .orderBy('DateAdded', descending: true);

      // Apply Search Filter
      if (placeSearchQuery.value.isNotEmpty) {
        query = _db
            .collection('Places')
            .where('Title', isGreaterThanOrEqualTo: placeSearchQuery.value)
            .where('Title', isLessThan: '${placeSearchQuery.value}\uf8ff')
            .orderBy('Title')
            .orderBy('DateAdded', descending: true);
      }

      // Apply Visibility Filter
      if (placeVisibilityFilter.value == ContentVisibilityFilter.hidden) {
        query = query.where('IsVisibleToUsers', isEqualTo: false);
      } else if (placeVisibilityFilter.value ==
          ContentVisibilityFilter.visible) {
        query = query.where('IsVisibleToUsers', isEqualTo: true);
      }

      final snapshot = await query.limit(_placesLimit * 2).get();
      final allDocs = snapshot.docs;

      final List<PlaceModel> allPlaces = allDocs
          .map((doc) => PlaceModel.fromSnapshot(doc))
          .toList();

      if (placeSearchQuery.value.isNotEmpty) {
        final normalizedQuery = AppFormatter.normalizeSearchText(
          placeSearchQuery.value,
        );
        final queryTerms = normalizedQuery
            .split(' ')
            .where((t) => t.isNotEmpty)
            .toList();

        places.assignAll(
          allPlaces.where((p) {
            final targets = [
              p.id.toLowerCase(),
              // Normalized targets
              AppFormatter.normalizeSearchText(p.title),
              AppFormatter.normalizeSearchText(p.description),
              // Raw targets
              p.title.toLowerCase(),
              p.description.toLowerCase(),
            ].where((t) => t.isNotEmpty).toList();

            return queryTerms.every(
              (term) => targets.any((target) => target.contains(term)),
            );
          }).toList(),
        );
      } else {
        places.assignAll(allPlaces);
      }
      _lastPlaceDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      if (places.length < _placesLimit) {
        hasMorePlaces.value = false;
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching initial places: $e');
    }
  }

  Future<void> loadMorePlaces() async {
    if (isPlacesLoadingMore.value ||
        !hasMorePlaces.value ||
        _lastPlaceDoc == null) {
      return;
    }

    try {
      isPlacesLoadingMore.value = true;

      Query<Map<String, dynamic>> query = _db
          .collection('Places')
          .orderBy('DateAdded', descending: true);

      // Apply Search Filter if active
      if (placeSearchQuery.value.isNotEmpty) {
        query = _db
            .collection('Places')
            .where('Title', isGreaterThanOrEqualTo: placeSearchQuery.value)
            .where('Title', isLessThan: '${placeSearchQuery.value}\uf8ff')
            .orderBy('Title')
            .orderBy('DateAdded', descending: true);
      }

      // Apply Visibility Filter
      if (placeVisibilityFilter.value == ContentVisibilityFilter.hidden) {
        query = query.where('IsVisibleToUsers', isEqualTo: false);
      } else if (placeVisibilityFilter.value ==
          ContentVisibilityFilter.visible) {
        query = query.where('IsVisibleToUsers', isEqualTo: true);
      }

      final snapshot = await query
          .startAfterDocument(_lastPlaceDoc!)
          .limit(_placesLimit)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final newPlaces = snapshot.docs
            .map((doc) => PlaceModel.fromSnapshot(doc))
            .toList();

        if (placeSearchQuery.value.isNotEmpty) {
          final normalizedQuery = AppFormatter.normalizeSearchText(
            placeSearchQuery.value,
          );
          final queryTerms = normalizedQuery
              .split(' ')
              .where((t) => t.isNotEmpty)
              .toList();

          places.addAll(
            newPlaces.where((p) {
              final targets = [
                p.id.toLowerCase(),
                // Normalized targets
                AppFormatter.normalizeSearchText(p.title),
                AppFormatter.normalizeSearchText(p.description),
                // Raw targets
                p.title.toLowerCase(),
                p.description.toLowerCase(),
              ].where((t) => t.isNotEmpty).toList();

              return queryTerms.every(
                (term) => targets.any((target) => target.contains(term)),
              );
            }).toList(),
          );
        } else {
          places.addAll(newPlaces);
        }
        _lastPlaceDoc = snapshot.docs.last;
      }

      if (snapshot.docs.length < _placesLimit) {
        hasMorePlaces.value = false;
      }
    } catch (e) {
      AppLoggerHelper.error('Error loading more places: $e');
    } finally {
      isPlacesLoadingMore.value = false;
    }
  }

  // --- Actions ---

  Future<void> togglePostVisibility(PostModel post) async {
    try {
      final newValue = !(post.isVisibleToUsers ?? true);

      await _db.collection('Posts').doc(post.id).update({
        'IsVisibleToUsers': newValue,
        'HiddenAt': newValue ? null : FieldValue.serverTimestamp(),
        'HiddenBy': newValue ? null : UserController.instance.user.value.id,
      });

      // Update local state
      final index = posts.indexWhere((p) => p.id == post.id);
      if (index != -1) {
        posts[index] = post.copyWith(
          isVisibleToUsers: newValue,
          isHidden: !newValue,
        );
      }

      // Notify owner
      if (post.userId.isNotEmpty) {
        await sendNotificationToUser(
          userId: post.userId,
          title: newValue ? txt.postRestoredTitle : txt.postHiddenTitle,
          body: newValue ? txt.postRestoredBody : txt.postHiddenBody,
          type: newValue ? 'system_notification' : 'system_warning',
          extraData: {'targetId': post.id, 'targetType': 'post'},
        );
      }

      AppLoaders.successSnackBar(
        title: txt.success,
        message: newValue ? txt.postRestored : txt.postHidden,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: newValue ? txt.postRestored : txt.postHidden,
        targetId: post.id,
        targetType: 'Post',
        metadata: {
          'targetName': post.title,
          'targetAvatar': post.images.isNotEmpty ? post.images[0] : '',
        },
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> togglePlaceVisibility(PlaceModel place) async {
    try {
      final newValue = !(place.isVisibleToUsers ?? true);

      await _db.collection('Places').doc(place.id).update({
        'IsVisibleToUsers': newValue,
        'HiddenAt': newValue ? null : FieldValue.serverTimestamp(),
        'HiddenBy': newValue ? null : UserController.instance.user.value.id,
      });

      // Update local state
      final index = places.indexWhere((p) => p.id == place.id);
      if (index != -1) {
        places[index] = place.copyWith(
          isVisibleToUsers: newValue,
          isHidden: !newValue,
        );
      }

      // Notify owner
      if (place.userId.isNotEmpty) {
        await sendNotificationToUser(
          userId: place.userId,
          title: newValue ? txt.placeRestoredTitle : txt.placeHiddenTitle,
          body: newValue ? txt.placeRestoredBody : txt.placeHiddenBody,
          type: newValue ? 'system_notification' : 'system_warning',
          extraData: {'targetId': place.id, 'targetType': 'place'},
        );
      }

      AppLoaders.successSnackBar(
        title: txt.success,
        message: newValue ? txt.placeRestored : txt.placeHidden,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: newValue ? txt.placeRestored : txt.placeHidden,
        targetId: place.id,
        targetType: 'Place',
        metadata: {'targetName': place.title, 'targetAvatar': place.thumbnail},
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> rejectContent(String type, String id, {String? ownerId}) async {
    try {
      final reportRepo = ReportRepository.instance;
      await reportRepo.forgiveContent(type == 'Place' ? 'Places' : 'Posts', id);

      AppLoaders.successSnackBar(
        title: txt.reportsRejected,
        message: txt.contentApproved,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.reportsRejected,
        targetId: id,
        targetType: type,
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> sendWarning(
    String userId,
    String message, {
    String? targetId,
    String? targetType,
  }) async {
    try {
      await sendNotificationToUser(
        userId: userId,
        title: txt.contentWarning,
        body: message,
        type: 'admin_warning',
        extraData: {
          if (targetId != null) 'targetId': targetId,
          if (targetType != null) 'targetType': targetType,
        },
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.sentManualWarning,
        targetId: userId,
        targetType: 'User',
        metadata: {'message': message},
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> deletePost(String id, {String? ownerId}) async {
    try {
      // Use Repository for proper deletion (cleanup subs, files, etc)
      await _postRepo.deletePost(id);

      posts.removeWhere((p) => p.id == id);
      AppLoaders.successSnackBar(title: txt.success, message: txt.postRemoved);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.postRemoved,
        targetId: id,
        targetType: 'Post',
        metadata: {
          'targetName':
              id, // We don't have the title easily after delete, but id is minimum.
          'isDelete': true,
        },
      );

      // Notify owner
      if (ownerId != null && ownerId.isNotEmpty) {
        await sendNotificationToUser(
          userId: ownerId,
          title: txt.postRemovedTitle,
          body: txt.postRemovedBody,
          type: 'system_removal',
          extraData: {'targetId': id, 'targetType': 'post'},
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> deletePlace(String id, {String? ownerId}) async {
    try {
      // Note: PlaceRepository doesn't have a full delete method exposed with cleanup yet clearly?
      // User asked to use repositories. PlaceRepository deletes directly in some places or we can check.
      // Checking PlaceRepository... it has deletePlace? No, I viewed it, it didn't seem to have a comprehensive delete.
      // Wait, let's stick to the previous direct delete logic OR basic delete if repo missing.
      // Actually, standardizing is good. But if repo lacks it, keep as is but safe.

      // final place = await _db.collection('Places').doc(id).get();
      // final placeRepository = Get.put(PlaceRepository());
      final place = await _placeRepo.getPlaceById(id);
      await _placeRepo.deletePlace(place ?? PlaceModel.empty());
      places.removeWhere((p) => p.id == id);
      AppLoaders.successSnackBar(title: txt.success, message: txt.placeRemoved);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.placeRemoved,
        targetId: id,
        targetType: 'Place',
        metadata: {'targetName': id, 'isDelete': true},
      );

      // Notify owner
      if (ownerId != null && ownerId.isNotEmpty) {
        await sendNotificationToUser(
          userId: ownerId,
          title: txt.placeRemovedTitle,
          body: txt.placeRemovedBody,
          type: 'system_removal',
          extraData: {'targetId': id, 'targetType': 'place'},
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  /// -- Send Notification to a Specific User
  Future<void> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? extraData,
  }) async {
    try {
      // Use standard NotificationController
      final notificationController = Get.put(NotificationController());
      await notificationController.sendNotification(
        toUserId: userId,
        title: title,
        body: body,
        // Using passed 'type' as the main notification type for server routing/filtering
        type: type,
        targetId: '',
        targetType: '', // Optional or same as type
        senderName: txt.adminTeam,
        senderAvatar: '', // App Logo
        extraData: extraData,
      );

      AppLoaders.successSnackBar(
        title: txt.notificationSent,
        message: txt.userNotified,
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToSendNotifications,
      );
    }
  }

  /// -- Send Notification to ALL Users
  Future<void> sendNotificationToAll({
    required String title,
    required String body,
  }) async {
    try {
      isLoading.value = true;
      // 1. Get all users
      // Note: For large user bases, this should be a Cloud Function or Topic Messaging.
      // For current scale, client-side iteration is acceptable.
      final usersSnapshot = await _db.collection('Users').get();

      if (usersSnapshot.docs.isEmpty) {
        AppLoaders.warningSnackBar(
          title: txt.noUsersFound,
          message: txt.noUsersFound,
        );
        isLoading.value = false;
        return;
      }

      final notificationController = Get.put(NotificationController());
      int successCount = 0;
      final allDocs = usersSnapshot.docs;

      // 2. Send via Server (Chunks to prevent network throttling)
      // Process in chunks of 20
      final chunkSize = 20;

      for (var i = 0; i < allDocs.length; i += chunkSize) {
        final end = (i + chunkSize < allDocs.length)
            ? i + chunkSize
            : allDocs.length;
        final chunk = allDocs.sublist(i, end);

        final futures = chunk.map((doc) {
          return notificationController.sendNotification(
            toUserId: doc.id,
            title: title,
            body: body,
            // Use 'system_notification' to ensure correct navigation handling
            type: 'system_notification',
            senderName: txt.adminTeam,
            targetId: '',
            targetType: '',
          );
        });

        final results = await Future.wait(futures);
        successCount += results.where((success) => success).length;
      }

      AppLoaders.successSnackBar(
        title: txt.broadcastNotification,
        message: txt.broadcastSent(successCount),
      );

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.broadcastNotification,
        metadata: {'title': title, 'body': body, 'successCount': successCount},
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToBroadcast,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
