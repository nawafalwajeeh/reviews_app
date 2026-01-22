import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'dart:async';

class AdminController extends GetxController {
  static AdminController get instance => Get.find();

  final _db = FirebaseFirestore.instance;
  final isLoading = false.obs;

  // Stats
  final totalUsers = 0.obs;
  final authenticatedUsers = 0.obs;
  final anonymousUsers = 0.obs;
  final totalPlaces = 0.obs;
  final totalPosts = 0.obs;
  final activeReports = 0.obs;
  final resolvedReports = 0.obs;
  final pendingReports = 0.obs;
  final totalCategories = 0.obs;

  // Pro Features: Intelligence
  final lastUpdated = Rx<DateTime>(DateTime.now());
  Timer? _refreshTimer;

  @override
  void onInit() {
    super.onInit();
    fetchStats();

    // Auto-Refresh every 5 minutes - Professional background task
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => refreshStats(),
    );
  }

  Future<void> fetchStats() async {
    try {
      isLoading.value = true;
      // Fetch User Count (excluding guests)
      // Note: Firestore doesn't provide a cheap count of total documents without using count() query or a counter doc.
      // But for this request, I will use .count() which is production ready.

      final usersQuery = await _db.collection('Users').count().get();
      totalUsers.value = usersQuery.count ?? 0;

      // Fetch Authenticated Users (non-empty email, no 'guest')
      final authUsersSnapshot = await _db
          .collection('Users')
          .where('Email', isNotEqualTo: '')
          .get();

      final authCount = authUsersSnapshot.docs.where((doc) {
        final email = doc.data()['Email'] as String? ?? '';
        return email.isNotEmpty && !email.contains('guest');
      }).length;

      authenticatedUsers.value = authCount;
      anonymousUsers.value = (totalUsers.value - authCount).clamp(
        0,
        totalUsers.value,
      );

      final placesQuery = await _db.collection('Places').count().get();
      totalPlaces.value = placesQuery.count ?? 0;

      final postsQuery = await _db.collection('Posts').count().get();
      totalPosts.value = postsQuery.count ?? 0;

      final categoriesQuery = await _db.collection('Categories').count().get();
      totalCategories.value = categoriesQuery.count ?? 0;

      final reportsQuery = await _db
          .collection('Reports')
          .where('Status', isEqualTo: 'pending')
          .count()
          .get();
      activeReports.value = reportsQuery.count ?? 0;
      pendingReports.value = reportsQuery.count ?? 0;

      final resolvedQuery = await _db
          .collection('Reports')
          .where('Status', isEqualTo: 'resolved')
          .count()
          .get();
      resolvedReports.value = resolvedQuery.count ?? 0;

      lastUpdated.value = DateTime.now();
    } catch (e) {
      AppLoggerHelper.error('Error fetching admin stats: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh stats
  Future<void> refreshStats() async => await fetchStats();

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }
}
