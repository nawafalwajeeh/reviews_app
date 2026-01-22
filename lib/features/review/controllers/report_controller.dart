import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/report/report_repository.dart';
import 'package:reviews_app/features/review/models/report_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:uuid/uuid.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';

class ReportController extends GetxController {
  static ReportController get instance => Get.find();

  final _repository = Get.put(ReportRepository());
  final _auth = FirebaseAuth.instance;

  Future<void> submitReport({
    required String contentId,
    required String contentType,
    required String reason,
    String description = '',
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw txt.youMustBeLoggedInToReport;
    }

    try {
      // 1. Check if already reported
      final hasReported = await _repository.hasUserReported(
        user.uid,
        contentId,
      );
      if (hasReported) {
        throw txt.alreadyReported;
      }

      // 2. Create Report Model
      final report = ReportModel(
        id: const Uuid().v4(),
        reporterId: user.uid,
        reportedContentId: contentId,
        type: contentType,
        reason: reason,
        description: description,
        timestamp: DateTime.now(),
      );

      // 3. Save Report
      await _repository.saveReport(report);

      // 4. Increment Count & Check Auto-Hide
      final collection = _getCollectionName(contentType);
      await _repository.incrementReportCount(collection, contentId);

      AppAuditService.instance.logAction(
        type: ActivityLogType.admin,
        description: txt.logReportedContent(contentType, reason),
        targetId: contentId,
        targetType: contentType.capitalizeFirst,
        metadata: {'reason': reason, 'details': description},
      );
    } catch (e) {
      AppLoggerHelper.error('Report Error: $e');
      rethrow;
    }
  }

  String _getCollectionName(String type) {
    switch (type) {
      case 'place':
        return 'Places';
        // return txt.places;
      case 'review':
        return 'Reviews';
        // return txt.reviews;
      case 'post':
        return 'Posts'; // Assuming 'Posts' collection exists
        // return txt.posts;
      default:
        return 'Places';
        // return txt.places;
    }
  }
}
