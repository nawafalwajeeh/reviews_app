import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:shared_preferences/shared_preferences.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/review/models/place_model.dart';

import 'package:reviews_app/utils/popups/guest_interceptor.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/features/review/models/creator_stats.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';
// import 'package:reviews_app/features/review/screens/creator/creator_details.dart'; // Unused
import 'package:reviews_app/common/widgets/user/paginated_user_list_sheet.dart';

class CreatorsController extends GetxController {
  static CreatorsController get instance => Get.find();
  AppLocalizations get txt => AppLocalizations.of(Get.context!);

  // Repositories & Controllers
  final userRepository = Get.put(UserRepository());
  final userController = UserController.instance;
  final placeController = PlaceController.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Observable Lists
  final RxList<UserModel> allCreators = <UserModel>[].obs;
  final RxList<UserModel> topCreators = <UserModel>[].obs;
  final RxList<UserModel> filteredCreators = <UserModel>[].obs;
  final RxList<PlaceModel> creatorPlaces = <PlaceModel>[].obs;

  // Search
  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  final isLoading = false.obs;
  final isFetchingPlaces = false.obs;

  // Sorting
  final Rx<CreatorSortOption> sortOption = CreatorSortOption.mostPlaces.obs;

  // Follow Management
  final RxMap<String, bool> followingStatus = <String, bool>{}.obs;
  final RxMap<String, int> followerCounts = <String, int>{}.obs;
  final RxMap<String, CreatorStats> creatorStats = <String, CreatorStats>{}.obs;

  // Current viewing creator
  final Rx<UserModel?> viewingCreator = Rx<UserModel?>(null);
  // Add to your controller
  Timer? _syncDebouncer;

  // --- PAGINATION STATE ---
  final RxBool isLoadingMoreCreators = false.obs;
  DocumentSnapshot? lastCreatorDocument;
  bool hasMoreCreators = true;
  final ScrollController creatorsScrollController =
      ScrollController(); // For AllCreatorsScreen

  // Add these Rx variables at the top of your controller
  final RxString selectedCategory = ''.obs;
  final RxList<String> availableCategories = <String>[
    'top_rated',
    'most_followers',
    'most_places',
    'newest',
  ].obs;

  @override
  void onInit() {
    super.onInit();
    _initStreamListeners();

    // Run migration once to fix existing data
    // _runMigrationOnce();

    fetchCreators(); // Initial fetch
    startFollowingStatusStream();
    creatorsScrollController.addListener(_onCreatorsScroll);
    updateTopCreatorsField();
  }

  @override
  void onClose() {
    creatorsScrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _onCreatorsScroll() {
    if (creatorsScrollController.hasClients) {
      final maxScroll = creatorsScrollController.position.maxScrollExtent;
      final currentScroll = creatorsScrollController.position.pixels;
      if (currentScroll >= maxScroll * 0.9 &&
          !isLoadingMoreCreators.value &&
          hasMoreCreators) {
        loadMoreCreators();
      }
    }
  }

  /// Update _initStreamListeners to include follower streams
  void _initStreamListeners() {
    ever(placeController.places, (_) {
      if (allCreators.isNotEmpty) {
        updateCreatorStats();
      }
    });

    // Start follower and following count streams for top creators
    ever(topCreators, (creators) {
      for (final creator in creators) {
        startFollowerCountStream(creator.id!);
        startFollowingCountStream(creator.id!);
      }
    });

    // Start follower and following count streams for viewing creator
    ever(viewingCreator, (creator) {
      if (creator != null) {
        startFollowerCountStream(creator.id!);
        startFollowingCountStream(creator.id!);
      }
    });
  }

  //   // Add this method to filter creators by category
  void filterByCategory(String category) {
    selectedCategory.value = category;

    if (category.isEmpty) {
      filteredCreators.assignAll(allCreators);
      return;
    }

    List<UserModel> filtered = [];

    switch (category) {
      case 'top_rated':
        filtered = [...allCreators]
          ..sort((a, b) {
            final aStats = creatorStats[a.id] ?? CreatorStats();
            final bStats = creatorStats[b.id] ?? CreatorStats();
            return bStats.averageRating.compareTo(aStats.averageRating);
          });
        break;

      case 'most_followers':
        filtered = [...allCreators]
          ..sort((a, b) {
            final aStats = creatorStats[a.id] ?? CreatorStats();
            final bStats = creatorStats[b.id] ?? CreatorStats();
            return bStats.followers.compareTo(aStats.followers);
          });
        break;

      case 'most_places':
        filtered = [...allCreators]
          ..sort((a, b) {
            final aStats = creatorStats[a.id] ?? CreatorStats();
            final bStats = creatorStats[b.id] ?? CreatorStats();
            return bStats.places.compareTo(aStats.places);
          });
        break;

      case 'newest':
        filtered = [...allCreators]..sort((a, b) => b.id!.compareTo(a.id!));
        break;
    }

    filteredCreators.assignAll(filtered);
  }

  /// Fetch creators from Firestore (Paginated)
  Future<void> fetchCreators() async {
    try {
      debugPrint('🔍 CreatorsController: Starting fetchCreators...');
      isLoading.value = true;
      hasMoreCreators = true;
      lastCreatorDocument = null;
      allCreators.clear();

      debugPrint('🔍 CreatorsController: Calling repository...');
      final result = await userRepository.fetchCreatorsPaginated(limit: 10);
      final newCreators = result.creators;
      lastCreatorDocument = result.lastDoc;

      debugPrint(
        '🔍 CreatorsController: Received ${newCreators.length} creators',
      );

      if (newCreators.length < 10) {
        hasMoreCreators = false;
      }

      // Calculate stats for these new creators
      debugPrint('🔍 CreatorsController: Calculating stats...');
      await _calculateStatsForCreators(newCreators);

      allCreators.assignAll(newCreators);
      allCreators.refresh();
      debugPrint(
        '🔍 CreatorsController: allCreators now has ${allCreators.length} items',
      );

      // Update top creators based on what we have (Partial view)
      // For true top creators global query, we'd need a separate logic/index.
      calculateTopCreators();
      debugPrint(
        '🔍 CreatorsController: topCreators now has ${topCreators.length} items',
      );

      // Load following status
      await loadFollowingStatus();
      debugPrint('✅ CreatorsController: fetchCreators completed successfully');
    } catch (e) {
      debugPrint('❌ Error fetching creators: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreCreators() async {
    if (isLoadingMoreCreators.value ||
        !hasMoreCreators ||
        lastCreatorDocument == null) {
      return;
    }

    try {
      isLoadingMoreCreators.value = true;

      final result = await userRepository.fetchCreatorsPaginated(
        limit: 10,
        startAfter: lastCreatorDocument,
      );
      final newCreators = result.creators;
      lastCreatorDocument = result.lastDoc;

      if (newCreators.length < 10) {
        hasMoreCreators = false;
      }

      if (newCreators.isNotEmpty) {
        // Calculate stats
        await _calculateStatsForCreators(newCreators);

        allCreators.addAll(newCreators);
        calculateTopCreators(); // Re-evaluate top from loaded
        await loadFollowingStatus();
      }
    } catch (e) {
      debugPrint('Error loading more creators: $e');
    } finally {
      isLoadingMoreCreators.value = false;
    }
  }

  /// Helper to calculate stats for a list of creators
  Future<void> _calculateStatsForCreators(List<UserModel> creators) async {
    final List<Future<void>> statTasks = creators.map((user) async {
      // Check if this user has created any places or posts
      final results = await Future.wait([
        _getUserPlacesCount(user.id!),
        _getUserPostsCount(user.id!),
      ]);

      final userPlacesCount = results[0];
      final userPostsCount = results[1];

      // Optimization: We are fetching stats even if 0, to display correct "0".

      // followers count - fetched from user specific doc usually, but user object has it potentially?
      // The fetchCreatorsPaginated returns UserModel from Users collection, which has 'followers' array.
      // Note: UserModel might not have mapped 'followers' array to a count/list property yet if using old model.
      // We rely on separate fetch or passed data.

      final followerCount = await userRepository
          .getFollowersCountStream(user.id!)
          .first;
      followerCounts[user.id!] = followerCount;

      final secondaryResults = await Future.wait([
        _getUserAverageRating(user.id!),
        _getUserTotalViews(user.id!),
        _getFollowingCountValue(user.id!),
        _getUserTotalLikesAndComments(user.id!),
      ]);

      final likesComments = secondaryResults[3] as Map<String, int>;

      creatorStats[user.id!] = CreatorStats(
        followers: followerCount,
        following: (secondaryResults[2] as num).toInt(),
        places: userPlacesCount,
        posts: userPostsCount,
        averageRating: (secondaryResults[0] as num).toDouble(),
        totalViews: (secondaryResults[1] as num).toInt(),
        totalLikes: likesComments['likes'] ?? 0,
        totalComments: likesComments['comments'] ?? 0,
      );
    }).toList();
    await Future.wait(statTasks);
  }

  /// Load all creators from Firestore (Refactored to fetchCreators)
  // @deprecated
  // Future<void> loadCreators() async {
  //   await fetchCreators();
  // }

  /// Helper to get following count without updating state inside the task
  Future<int> _getFollowingCountValue(String userId) async {
    try {
      final followingSnapshot = await _db
          .collection('Users')
          .doc(userId)
          .collection('Following')
          .get();
      return followingSnapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  /// Get count of places created by a user
  Future<int> _getUserPlacesCount(String userId) async {
    try {
      final query = await _db
          .collection('Places')
          .where('UserId', isEqualTo: userId)
          .count()
          .get();
      return query.count!;
    } catch (e) {
      return 0;
    }
  }

  /// Get count of posts shared by a user
  Future<int> _getUserPostsCount(String userId) async {
    try {
      final query = await _db
          .collection('Posts')
          .where('userId', isEqualTo: userId)
          .count()
          .get();
      return query.count!;
    } catch (e) {
      return 0;
    }
  }

  /// Get average rating of user's places
  Future<double> _getUserAverageRating(String userId) async {
    try {
      final query = await _db
          .collection('Places')
          .where('UserId', isEqualTo: userId)
          .get();

      if (query.docs.isEmpty) return 0.0;

      double totalRating = 0;
      int count = 0;

      for (final doc in query.docs) {
        final data = doc.data();
        final rating = (data['AverageRating'] as num?)?.toDouble() ?? 0.0;
        if (rating > 0) {
          totalRating += rating;
          count++;
        }
      }

      return count > 0 ? totalRating / count : 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  /// Get total views of user's places
  Future<int> _getUserTotalViews(String userId) async {
    try {
      final query = await _db
          .collection('Places')
          .where('UserId', isEqualTo: userId)
          .get();

      int totalViews = 0;
      for (final doc in query.docs) {
        final data = doc.data();
        totalViews += (data['ViewCount'] as int?) ?? 0;
      }

      return totalViews;
    } catch (e) {
      return 0;
    }
  }

  /// Get total likes and comments across all places and posts
  Future<Map<String, int>> _getUserTotalLikesAndComments(String userId) async {
    try {
      final results = await Future.wait([
        _db.collection('Places').where('UserId', isEqualTo: userId).get(),
        _db.collection('Posts').where('userId', isEqualTo: userId).get(),
      ]);

      int totalLikes = 0;
      int totalComments = 0;

      // Places Stats
      for (final doc in results[0].docs) {
        final data = doc.data();
        totalLikes += (data['likeCount'] as int?) ?? 0;
        totalComments += (data['reviewsCount'] as int?) ?? 0;
      }

      // Posts Stats
      for (final doc in results[1].docs) {
        final data = doc.data();
        totalLikes += (data['likeCount'] as int?) ?? 0;
        totalComments += (data['commentCount'] as int?) ?? 0;
      }

      return {'likes': totalLikes, 'comments': totalComments};
    } catch (e) {
      return {'likes': 0, 'comments': 0};
    }
  }

  /// Load following status for current user
  Future<void> loadFollowingStatus() async {
    try {
      final currentUserId = AuthenticationRepository.instance.getUserID;
      if (currentUserId.isEmpty) return;

      final currentUserDoc = await _db
          .collection('Users')
          .doc(currentUserId)
          .get();
      if (currentUserDoc.exists) {
        final data = currentUserDoc.data() ?? {};
        final following =
            (data['following'] as List<dynamic>?)?.cast<String>() ?? [];

        // Update following status for each creator
        for (final creator in allCreators) {
          followingStatus[creator.id!] = following.contains(creator.id);
        }
      }
    } catch (e) {
      debugPrint('Error loading following status: $e');
    }
  }

  /// Check if current user is following a creator
  bool isFollowing(String creatorId) {
    return followingStatus[creatorId] ?? false;
  }

  /// Search creators by name or username
  void searchCreators(String query) {
    searchQuery.value = query.toLowerCase();

    if (query.isEmpty) {
      filteredCreators.clear();
      return;
    }

    final results = allCreators.where((creator) {
      return creator.fullName.toLowerCase().contains(query) ||
          creator.userName.toLowerCase().contains(query) ||
          creator.email.toLowerCase().contains(query);
    }).toList();

    filteredCreators.assignAll(results);
  }

  /// Clear search
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    filteredCreators.clear();
  }

  /// Sort creators based on selected option
  void sortCreators() {
    switch (sortOption.value) {
      case CreatorSortOption.mostPlaces:
        allCreators.sort((a, b) {
          final aStats = creatorStats[a.id] ?? CreatorStats();
          final bStats = creatorStats[b.id] ?? CreatorStats();
          return bStats.places.compareTo(aStats.places);
        });
        break;

      case CreatorSortOption.topRated:
        allCreators.sort((a, b) {
          final aStats = creatorStats[a.id] ?? CreatorStats();
          final bStats = creatorStats[b.id] ?? CreatorStats();
          return bStats.averageRating.compareTo(aStats.averageRating);
        });
        break;

      case CreatorSortOption.mostFollowers:
        allCreators.sort((a, b) {
          final aStats = creatorStats[a.id] ?? CreatorStats();
          final bStats = creatorStats[b.id] ?? CreatorStats();
          return bStats.followers.compareTo(aStats.followers);
        });
        break;

      case CreatorSortOption.newest:
        // Sort by user ID (assuming newer users have later IDs)
        allCreators.sort((a, b) => b.id!.compareTo(a.id!));
        break;

      case CreatorSortOption.name:
        allCreators.sort((a, b) => a.fullName.compareTo(b.fullName));
        break;
    }
  }

  /// Set sort option and re-sort
  void setSortOption(CreatorSortOption option) {
    sortOption.value = option;
    sortCreators();
    calculateTopCreators();
  }

  /// Calculate top creators based on activity and popularity
  /// PRODUCTION-READY: Adaptive algorithm that scales with platform growth
  void calculateTopCreators() {
    if (allCreators.isEmpty) {
      topCreators.clear();
      return;
    }

    // Phase 1: Manual Overrides - Always include users with isTopCreator = true
    final manualTopCreators = allCreators
        .where((creator) => creator.isTopCreator)
        .toList();

    // Phase 2: Dynamic activity-based selection
    final totalCreators = allCreators.length;

    // Filter out manual ones from dynamic calculation to avoid duplicates
    final remainingCreators = allCreators
        .where((creator) => !creator.isTopCreator)
        .toList();

    var dynamicTopCreators = remainingCreators.where((creator) {
      final stats = creatorStats[creator.id] ?? CreatorStats();
      final totalContent = stats.places + stats.posts;
      final totalEngagement = stats.totalLikes + stats.totalComments;

      // Adaptive thresholds
      final minContributions = totalCreators > 50 ? 3 : 2;
      final minEngagement = totalCreators > 50 ? 15 : 10;
      final minRating = 4.3;

      return totalContent >= minContributions ||
          totalEngagement >= minEngagement ||
          (stats.averageRating >= minRating &&
              totalContent >= minContributions);
    }).toList();

    // Phase 3: Fallback for dynamic selection
    if (dynamicTopCreators.length < 5 && remainingCreators.length >= 5) {
      dynamicTopCreators = remainingCreators.where((creator) {
        final stats = creatorStats[creator.id] ?? CreatorStats();
        final totalContent = stats.places + stats.posts;
        return totalContent >= 1;
      }).toList();
    }

    // Sort dynamic ones by score
    dynamicTopCreators.sort((a, b) {
      final aScore = _calculateCreatorScore(a);
      final bScore = _calculateCreatorScore(b);
      return bScore.compareTo(aScore);
    });

    // Combine: Manual first, then dynamic
    final combined = [...manualTopCreators, ...dynamicTopCreators];

    // Take top 10 (or fewer if not enough qualify)
    topCreators.assignAll(combined.take(10));

    // Debounce sync calls (wait 2 seconds after last change)
    _syncDebouncer?.cancel();
    _syncDebouncer = Timer(Duration(seconds: 2), () {
      syncTopCreatorsAutomatically();
    });
  }

  /// One-line migration for current top creators
  Future<void> updateTopCreatorsField() async {
    final batch = _db.batch();
    for (final creator in topCreators) {
      if (creator.id != null) {
        batch.update(_db.collection('Users').doc(creator.id!), {
          'isTopCreator': true,
        });
      }
    }
    await batch.commit();
    debugPrint('✅ Updated ${topCreators.length} top creators');
  }

  /// Simple automatic sync - call this after calculateTopCreators()
  Future<void> syncTopCreatorsAutomatically() async {
    try {
      // Don't sync if empty
      if (topCreators.isEmpty) return;

      // Get current top creators from Firestore
      final topSnapshot = await _db
          .collection('Users')
          .where('isTopCreator', isEqualTo: true)
          .limit(20)
          .get();

      final currentTopIds = topSnapshot.docs.map((d) => d.id).toSet();
      final newTopIds = topCreators
          .map((c) => c.id!)
          .whereType<String>()
          .toSet();

      // Find differences
      final toAdd = newTopIds.difference(currentTopIds);
      final toRemove = currentTopIds.difference(newTopIds);

      // Update if needed
      if (toAdd.isNotEmpty || toRemove.isNotEmpty) {
        final batch = _db.batch();

        // Add new top creators
        for (final userId in toAdd) {
          batch.update(_db.collection('Users').doc(userId), {
            'isTopCreator': true,
            'becameTopCreatorAt': FieldValue.serverTimestamp(),
          });

          // Notify User
          try {
            final notificationController = Get.put(NotificationController());
            notificationController.sendNotification(
              toUserId: userId,
              title: txt.congratulations,
              body: txt.topCreatorNotificationBody,
              type: 'system_notification',
              // senderName: 'Admin Team',
              senderName: txt.adminTeam,
              extraData: {'targetId': userId, 'targetType': 'creator_status'},
            );
          } catch (e) {
            debugPrint('Error sending top creator notification: $e');
          }

          AppAuditService.instance.logAction(
            type: ActivityLogType.user,
            description: txt.logSystemPromotedUserToTopCreator,
            targetId: userId,
            targetType: 'User',
          );
        }

        // Remove old top creators
        for (final userId in toRemove) {
          batch.update(_db.collection('Users').doc(userId), {
            'isTopCreator': false,
          });
        }

        await batch.commit();
        debugPrint(
          '✅ Synced ${toAdd.length} added, ${toRemove.length} removed',
        );
      }
    } catch (e) {
      debugPrint('⚠️ Sync error: $e');
    }
  }

  /// Calculate comprehensive creator score using weighted algorithm
  /// Weights are based on industry best practices (Instagram, YouTube, etc.)
  double _calculateCreatorScore(UserModel creator) {
    final stats = creatorStats[creator.id] ?? CreatorStats();

    // Weighted scoring algorithm:
    // - Places (3.0): Primary content, highest weight
    // - Posts (1.5): Secondary content
    // - Likes (0.3): Community approval
    // - Comments (0.5): Active engagement (worth more than likes)
    // - Followers (2.0): Influence and reach
    // - Rating (10.0): Quality is most important
    return (stats.places * 3.0) +
        (stats.posts * 1.5) +
        (stats.totalLikes * 0.3) +
        (stats.totalComments * 0.5) +
        (stats.followers * 2.0) +
        (stats.averageRating * 10.0);
  }

  /// Update creator stats from places and posts
  void updateCreatorStats() {
    for (final creator in allCreators) {
      final userPlaces = placeController.places
          .where((place) => place.userId == creator.id)
          .toList();

      // We need a way to get post count here too, or just keep what's in stats if only places changed.
      // However, usually updateCreatorStats is called when places change.
      // If we want it to be fully correct, we should fetch post count too.
      // Since updateCreatorStats is not async, we might just keep the existing posts count.

      final currentStats = creatorStats[creator.id] ?? CreatorStats();

      if (userPlaces.isNotEmpty) {
        final totalRating = userPlaces
            .map((p) => p.averageRating)
            .reduce((a, b) => a + b);
        final avgRating = totalRating / userPlaces.length;

        final totalViews = userPlaces
            .map((p) => p.viewCount)
            .reduce((a, b) => a + b);

        creatorStats[creator.id!] = currentStats.copyWith(
          followers: followerCounts[creator.id] ?? 0,
          places: userPlaces.length,
          averageRating: avgRating,
          totalViews: totalViews,
        );
      }
    }
  }

  /// Load places for a specific creator
  Future<void> loadCreatorPlaces(String creatorId) async {
    try {
      isFetchingPlaces.value = true;
      creatorPlaces.clear();

      final query = await _db
          .collection('Places')
          .where('UserId', isEqualTo: creatorId)
          .orderBy('DateAdded', descending: true)
          .get();

      final places = query.docs
          .map((doc) => PlaceModel.fromSnapshot(doc))
          .toList();

      creatorPlaces.assignAll(places);
    } catch (e) {
      debugPrint('Error loading creator places: $e');
    } finally {
      isFetchingPlaces.value = false;
    }
  }

  /// Set current viewing creator and load their places
  Future<void> setViewingCreator(UserModel creator) async {
    viewingCreator.value = creator;
    await loadCreatorPlaces(creator.id!);
    // Start count streams for this creator
    startFollowerCountStream(creator.id!);
    startFollowingCountStream(creator.id!);
  }

  /// Get stats for a creator
  CreatorStats getCreatorStats(String creatorId) {
    return creatorStats[creatorId] ?? CreatorStats();
  }

  /// Get places count for a creator
  int getCreatorPlacesCount(String creatorId) {
    return creatorStats[creatorId]?.places ?? 0;
  }

  /// Refresh creators list
  @override
  Future<void> refresh() async {
    await fetchCreators();
  }

  /// Show followers popup for a creator
  void showFollowersPopup(String creatorId, BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return PaginatedUserListSheet(
            title: txt.followers,
            scrollController: scrollController,
            countStream: userRepository.getFollowersCountStream(creatorId),
            fetchUsers: (cursor) async {
              // Pass cursor (DocumentSnapshot) directly
              final doc = cursor as DocumentSnapshot?;
              final result = await userRepository.fetchFollowersPaginated(
                uid: creatorId,
                limit: 15, // Increase limit slightly for list
                startAfter: doc,
              );
              return (users: result.users, nextCursor: result.lastDoc);
            },
            // emptyMessage: 'No followers yet',
            emptyMessage: txt.noFollowersYet,
          );
        },
      ),
    );
  }

  /// Show following popup for a user
  void showFollowingPopup(String userId, BuildContext context) {
    List<String>? cachedIds;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return PaginatedUserListSheet(
            title: txt.following,
            scrollController: scrollController,
            countStream: userRepository.getFollowingCountStream(userId),
            fetchUsers: (cursor) async {
              // 1. Fetch IDs if not cached
              cachedIds ??= await userRepository.getFollowingIds(userId);

              final ids = cachedIds!;
              final offset = (cursor as int?) ?? 0;

              if (ids.isEmpty || offset >= ids.length) {
                return (users: <UserModel>[], nextCursor: null);
              }

              // 2. Slice
              final end = (offset + 15) > ids.length
                  ? ids.length
                  : (offset + 15);
              final chunk = ids.sublist(offset, end);

              // 3. Fetch details
              final users = await userRepository.fetchUsersByIds(chunk);

              // 4. Determine next cursor
              final nextOffset = end < ids.length ? end : null;

              return (users: users, nextCursor: nextOffset);
            },
            // emptyMessage: 'Not following anyone',
            emptyMessage: txt.noFollowingYet,
          );
        },
      ),
    );
  }

  /// Toggle follow/unfollow a creator
  Future<void> toggleFollow(String creatorId) async {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    if (currentUserId.isEmpty ||
        AuthenticationRepository.instance.isGuestUser) {
      AppGuestInterceptor.showSignInPrompt();
      return;
    }

    // Prevent self-follow
    if (currentUserId == creatorId) {
      Get.snackbar(
        txt.submissionFailed,
        txt.cannotFollowSelf,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Capture original state for potential revert
    final bool isCurrentlyFollowing = followingStatus[creatorId] ?? false;

    try {
      // Optimistic UI update - update immediately
      followingStatus[creatorId] = !isCurrentlyFollowing;

      // Update follower count immediately
      final currentCount = followerCounts[creatorId] ?? 0;
      final newCount = isCurrentlyFollowing
          ? currentCount - 1
          : currentCount + 1;
      followerCounts[creatorId] = newCount;

      // Update stats
      final currentStats = creatorStats[creatorId] ?? CreatorStats();
      creatorStats[creatorId] = currentStats.copyWith(followers: newCount);

      // Update in Firestore
      await userRepository.toggleFollowCreator(creatorId, currentUserId);

      // Trigger notification if followed
      if (!isCurrentlyFollowing) {
        Get.find<NotificationController>().sendNewFollowerNotification(
          followedUserId: creatorId,
          // followedUserId: currentUserId,
        );
      }

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.user,
        description: isCurrentlyFollowing
            ? txt.unfollowedAUser
            : txt.followedAUser,
        targetId: creatorId,
        targetType: 'User',
        metadata: {'creatorName': getCreatorName(creatorId)},
      );

      // Show feedback
      Get.snackbar(
        isCurrentlyFollowing ? txt.unfollowed : txt.followingSuccess,
        isCurrentlyFollowing
            ? txt.youUnfollowedCreator(getCreatorName(creatorId))
            : txt.youAreNowFollowingCreator(getCreatorName(creatorId)),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      // Revert on error
      followingStatus[creatorId] = isCurrentlyFollowing;

      // Revert counts (approximation)
      final currentCount = followerCounts[creatorId] ?? 0;
      final revertedCount = isCurrentlyFollowing
          ? currentCount + 1
          : currentCount - 1; // Reverse logic
      followerCounts[creatorId] = revertedCount;

      Get.snackbar(
        txt.submissionFailed,
        '${txt.updateFailed}: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Helper to get creator name
  String getCreatorName(String creatorId) {
    final creator = allCreators.firstWhereOrNull((c) => c.id == creatorId);
    // return creator?.fullName ?? 'Creator';
    return creator?.fullName ?? txt.creator;
  }

  /// Stream for real-time follower count
  void startFollowerCountStream(String creatorId) {
    _db.collection('Users').doc(creatorId).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        final followers = List<String>.from(data['followers'] ?? []);
        followerCounts[creatorId] = followers.length;

        // Update stats
        final currentStats = creatorStats[creatorId] ?? CreatorStats();
        creatorStats[creatorId] = currentStats.copyWith(
          followers: followers.length,
        );
      }
    });
  }

  /// Stream for real-time following status
  // void startFollowingStatusStream() {
  //   final currentUserId = AuthenticationRepository.instance.getUserID;
  //   if (currentUserId.isEmpty) return;
  //   _db.collection('Users').doc(currentUserId).snapshots().listen((snapshot) {
  //     if (snapshot.exists) {
  //       final data = snapshot.data()!;
  //       final following = List<String>.from(data['following'] ?? []);

  //       // Sync with followingStatus Map for all tracked creators
  //       // This ensures searched creators or viewed creators also get updated
  //       // final Set<String> allTrackedIds = {
  //       //   ...followingStatus.keys,
  //       //   ...following,
  //       // };
  //       // for (final id in allTrackedIds) {
  //       //   followingStatus[id] = following.contains(id);
  //       // }
  //       followingStatus.refresh();
  //     }
  //   });
  // }
  void startFollowingStatusStream() {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    if (currentUserId.isEmpty) return;

    _db.collection('Users').doc(currentUserId).snapshots().listen((snapshot) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        final following = List<String>.from(data['following'] ?? []);

        final Map<String, bool> newStatus = {
          for (var id in following) id: true,
        };
        followingStatus.assignAll(newStatus);

        followingStatus.refresh();
      }
    });
  }

  /// Build follow button for user in list
  // Widget _buildFollowButton(String targetUserId) {
  //   return Obx(() {
  //     final isFollowing = followingStatus[targetUserId] ?? false;

  //     return ElevatedButton(
  //       onPressed: () => toggleFollow(targetUserId),
  //       style: ElevatedButton.styleFrom(
  //         backgroundColor: isFollowing ? Colors.grey.shade300 : Colors.blue,
  //         foregroundColor: isFollowing ? Colors.black : Colors.white,
  //         minimumSize: const Size(100, 36),
  //         padding: const EdgeInsets.symmetric(horizontal: 16),
  //       ),
  //       child: Text(isFollowing ? txt.unfollow : txt.follow),
  //     );
  //   });
  // }

  /// Stream for real-time following count
  void startFollowingCountStream(String creatorId) {
    userRepository.getFollowingCountStream(creatorId).listen((int count) {
      // Update stats
      final currentStats = creatorStats[creatorId] ?? CreatorStats();
      creatorStats[creatorId] = currentStats.copyWith(following: count);
    });
  }
}
