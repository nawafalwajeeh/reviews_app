import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/utils/formatters/formatter.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';

class AdminUserController extends GetxController {
  static AdminUserController get instance => Get.find();

  final _db = FirebaseFirestore.instance;
  AppLocalizations get txt => AppLocalizations.of(Get.context!);
  final _userRepo = UserRepository.instance;
  final isLoading = false.obs;
  final users = <UserModel>[].obs;

  /// Fetch users
  /// [anonymousOnly] if true, fetches only anonymous users (empty email or isAnonymous field)
  Future<void> fetchUsers({bool anonymousOnly = false}) async {
    try {
      isLoading.value = true;
      Query<Map<String, dynamic>> query = _db
          .collection('Users')
          .orderBy('Username')
          .limit(50);

      // Note: Firestore doesn't allow inequality filters on different fields easily without composite indexes.
      // For anonymous, we typically check if Email is empty or null.
      // But query for empty string is: where('Email', isEqualTo: '')

      if (anonymousOnly) {
        query = _db.collection('Users').where('Email', isEqualTo: '');
      }

      final snapshot = await query.get();
      users.value = snapshot.docs
          .map((doc) => UserModel.fromSnapshot(doc))
          .toList();

      // Ensure we don't have empty list if we expected results
      if (users.isEmpty && !anonymousOnly) {
        AppLoggerHelper.info('No users found in standard fetch');
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching users: $e');
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      // await _db.collection('Users').doc(userId).delete();
      final user = Get.put(UserRepository());
      await user.deleteUserCompletely(userId);
      // Also delete related data? (Optional but good practice)
      // For now, just delete the user document as requested.

      users.removeWhere((u) => u.id == userId);
      AppLoaders.successSnackBar(title: txt.success, message: txt.userDeleted);

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.userDeleted,
        targetId: userId,
        targetType: 'User',
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> deleteAllAnonymousUsers() async {
    try {
      isLoading.value = true;

      // Query all anonymous users (batch delete)
      final snapshot = await _db
          .collection('Users')
          .where('Email', isEqualTo: '')
          .get();

      if (snapshot.docs.isEmpty) {
        AppLoaders.warningSnackBar(
          title: txt.warning,
          message: txt.noAnonymousUsersFound,
        );
        return;
      }

      final batch = _db.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      // Clear local list if we were viewing them
      users.removeWhere((u) => u.email.isEmpty);

      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.bulkDeletedAnonymous(snapshot.docs.length),
      );

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.bulkDeletedAnonymous(snapshot.docs.length),
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Send a custom notification to a single user via the server
  Future<void> sendCustomNotification(UserModel user, String message) async {
    try {
      final notificationController = Get.put(NotificationController());

      final success = await notificationController.sendNotification(
        toUserId: user.id ?? '',
        type: 'admin_notification',
        title: txt.messageFromAdmin,
        body: message,
        senderName: txt.adminTeam,
        extraData: {
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
          'adminSource': 'user_management',
        },
      );

      if (success) {
        AppLoaders.successSnackBar(
          title: txt.success,
          message: txt.notificationSentToName(user.fullName),
        );

        // Pro Logging
        AppAuditService.instance.logAdminAction(
          txt.sentCustomNotificationToName(user.fullName),
          targetId: user.id,
          targetType: 'User',
          metadata: {'message': message},
        );
      } else {
        AppLoaders.errorSnackBar(
          title: txt.error,
          message: txt.failedToSendNotifications,
        );
      }
    } catch (e) {
      AppLoggerHelper.error('Error sending custom notification: $e');
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  /// Search Users by Username or Email (Pro Feature: Single-letter & Partial Support)
  Future<void> searchUsers(String query) async {
    try {
      if (query.trim().isEmpty) {
        await fetchUsers();
        return;
      }

      isLoading.value = true;
      final searchText = query.trim();
      final normalizedQuery = AppFormatter.normalizeSearchText(searchText);
      final queryTerms = normalizedQuery
          .split(' ')
          .where((t) => t.isNotEmpty)
          .toList();

      // PRO SEARCH: Fetch a wide range of recent users and filter LOCALLY
      final snapshot = await _db
          .collection('Users')
          .orderBy('Username')
          .limit(500) // Increase limit for better coverage
          .get();

      final List<UserModel> filteredUsers = snapshot.docs
          .map((doc) => UserModel.fromSnapshot(doc))
          .where((u) {
            final targets = [
              u.id?.toLowerCase() ?? '',
              // Normalized targets
              AppFormatter.normalizeSearchText(u.userName),
              AppFormatter.normalizeSearchText(u.email),
              AppFormatter.normalizeSearchText(u.fullName),
              // Raw targets
              u.userName.toLowerCase(),
              u.email.toLowerCase(),
              u.fullName.toLowerCase(),
            ].where((t) => t.isNotEmpty).toList();

            // ALL query terms must match AT LEAST ONE target field
            return queryTerms.every(
              (term) => targets.any((target) => target.contains(term)),
            );
          })
          .toList();

      users.assignAll(filteredUsers);
    } catch (e) {
      AppLoggerHelper.error('Error searching users: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Specialized Actions with Notifications & Logs
  Future<void> toggleBan(UserModel user) async {
    try {
      final currentUser = UserController.instance.user.value;
      final isSuperAdmin = currentUser.role == 'superAdmin';

      // RBAC Security Check
      if (!isSuperAdmin) {
        if (user.role == 'superAdmin' || user.role == 'admin') {
          AppLoaders.warningSnackBar(
            title: txt.restricted,
            message: txt.actionNotAllowedForRole,
          );
          return;
        }
      }

      if (user.isBanned) {
        await _userRepo.unbanUser(user.id!);
        AppLoaders.successSnackBar(
          title: txt.success,
          message: txt.userUnbanned,
        );
      } else {
        await _userRepo.banUser(user.id!);
        AppLoaders.successSnackBar(title: txt.success, message: txt.userBanned);
      }

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.banActionDescription(user.fullName, !user.isBanned),
        targetId: user.id,
        targetType: 'User',
        metadata: {
          'targetName': user.fullName,
          'targetAvatar': user.profilePicture,
        },
      );

      // Automated Notification
      final notificationController = Get.put(NotificationController());
      await notificationController.sendNotification(
        toUserId: user.id ?? '',
        type: 'account_status',
        title: user.isBanned
            ? txt.accountUnbannedTitle
            : txt.accountBannedTitle,
        body: user.isBanned ? txt.accountUnbannedBody : txt.accountBannedBody,
        senderName: txt.adminTeam,
      );

      refreshUserInList(user.id!);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> updateRole(UserModel user, String newRole) async {
    try {
      final currentUser = UserController.instance.user.value;
      if (currentUser.role != 'superAdmin') {
        AppLoaders.warningSnackBar(
          title: txt.restricted,
          message: txt.superAdminRoleChangeOnly,
        );
        return;
      }

      await _db.collection('Users').doc(user.id).update({'Role': newRole});
      AppLoaders.successSnackBar(title: txt.success, message: txt.roleUpdated);

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.roleChangeDescription(user.fullName, newRole),
        targetId: user.id,
        targetType: 'User',
        metadata: {
          'oldRole': user.role,
          'newRole': newRole,
          'targetName': user.fullName,
          'targetAvatar': user.profilePicture,
        },
      );

      // Automated Notification
      final notificationController = Get.put(NotificationController());
      await notificationController.sendNotification(
        toUserId: user.id ?? '',
        type: 'role_update',
        title: txt.roleUpdatedTitle,
        body: txt.roleUpdatedBody(newRole),
        senderName: txt.adminTeam,
      );

      refreshUserInList(user.id!);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> toggleCreatorStatus(UserModel user) async {
    try {
      final newStatus = !user.hasCreatedPlaces;
      await _db.collection('Users').doc(user.id).update({
        'hasCreatedPlaces': newStatus,
      });
      AppLoaders.successSnackBar(
        title: txt.success,
        message: newStatus ? txt.userSetAsCreator : txt.creatorProfileDemoted,
      );

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.creatorStatusDescription(user.fullName, newStatus),
        targetId: user.id,
        targetType: 'User',
        metadata: {
          'targetName': user.fullName,
          'targetAvatar': user.profilePicture,
        },
      );

      // Automated Notification
      if (newStatus) {
        final notificationController = Get.put(NotificationController());
        await notificationController.sendNotification(
          toUserId: user.id ?? '',
          type: 'creator_promotion',
          title: txt.congratulations,
          body: txt.creatorPromotionBody,
          senderName: txt.adminTeam,
        );
      }

      refreshUserInList(user.id!);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> toggleTopCreatorStatus(UserModel user) async {
    try {
      final newStatus = !user.isTopCreator;
      await _db.collection('Users').doc(user.id).update({
        'IsTopCreator': newStatus,
        'hasCreatedPlaces': true,
      });
      AppLoaders.successSnackBar(
        title: txt.success,
        message: newStatus
            ? txt.userPromotedToTopCreator
            : txt.topCreatorDemotedMessage,
      );

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.topCreatorStatusDescription(user.fullName, newStatus),
        targetId: user.id,
        targetType: 'User',
      );

      // Automated Notification
      if (newStatus) {
        final notificationController = Get.put(NotificationController());
        await notificationController.sendNotification(
          toUserId: user.id ?? '',
          type: 'top_creator_promotion',
          title: txt.legendaryStatus,
          body: txt.topCreatorPromotionBody,
          senderName: txt.adminTeam,
        );
      }

      refreshUserInList(user.id!);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> toggleContentCreationStatus(UserModel user) async {
    try {
      final newStatus = !user.canCreateContent;
      await _db.collection('Users').doc(user.id).update({
        'CanCreateContent': newStatus,
      });
      AppLoaders.successSnackBar(
        title: txt.success,
        message: newStatus
            ? txt.userCanCreateContentMessage
            : txt.creationAbilityRestrictedMessage,
      );

      // Pro Logging
      AppAuditService.instance.logAdminAction(
        txt.contentCreationStatusDescription(user.fullName, newStatus),
        targetId: user.id,
        targetType: 'User',
      );

      refreshUserInList(user.id!);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  /// Refresh a single user in the local list
  Future<void> refreshUserInList(String userId) async {
    try {
      final doc = await _db.collection('Users').doc(userId).get();
      if (doc.exists) {
        final updatedUser = UserModel.fromSnapshot(doc);
        final index = users.indexWhere((u) => u.id == userId);
        if (index != -1) {
          users[index] = updatedUser;
          users.refresh();
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error refreshing user in list: $e');
    }
  }

  String getChatRoomId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }
}
