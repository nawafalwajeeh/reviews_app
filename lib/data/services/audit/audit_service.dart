import 'package:get/get.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppAuditService extends GetxController {
  static AppAuditService get instance => Get.isRegistered<AppAuditService>()
      ? Get.find<AppAuditService>()
      : Get.put(AppAuditService());

  final _db = FirebaseFirestore.instance;

  /// Centralized Logging Method
  /// [type] uses ActivityLogType directly or as a string.
  /// [description] Clear human-readable text.
  /// [targetId] and [targetType] for linking to specific entities.
  Future<void> logAction({
    required ActivityLogType type,
    required String description,
    String? targetId,
    String? targetType,
    Map<String, dynamic>? metadata,
    String? overrideUserName,
    String? overrideUserAvatar,
  }) async {
    try {
      final userController = UserController.instance;
      final currentUser = userController.user.value;

      final log = ActivityLogModel(
        userId: currentUser.id?.isNotEmpty == true
            ? currentUser.id!
            : (targetId ??
                  'system'), // Fallback to targetId if userId is empty (e.g. login)
        userName:
            overrideUserName ??
            (currentUser.fullName.isNotEmpty
                ? currentUser.fullName
                : 'System/Guest'),
        userAvatar: overrideUserAvatar ?? currentUser.profilePicture,
        userRole: currentUser.role.isNotEmpty ? currentUser.role : 'guest',
        type: type.name,
        description: description,
        targetId: targetId,
        targetType: targetType,
        metadata: metadata,
        timestamp: DateTime.now(),
      );

      // Async save - don't await to avoid UI blocking if network is slow
      _db
          .collection('ActivityLogs')
          .add(log.toJson())
          .then((_) {
            // Success silent
          })
          .catchError((e) {
            AppLoggerHelper.error('Firestore Audit Logging Failed: $e');
          });
    } catch (e) {
      AppLoggerHelper.error('Audit Service Error: $e');
    }
  }

  /// Specialized shortcut for Admin actions
  void logAdminAction(
    String description, {
    String? targetId,
    String? targetType,
    Map<String, dynamic>? metadata,
  }) {
    logAction(
      type: ActivityLogType.admin,
      description: description,
      targetId: targetId,
      targetType: targetType,
      metadata: metadata,
    );
  }

  /// Specialized shortcut for System updates
  void logSystemUpdate(String description, {Map<String, dynamic>? metadata}) {
    logAction(
      type: ActivityLogType.system,
      description: description,
      metadata: metadata,
    );
  }
}
