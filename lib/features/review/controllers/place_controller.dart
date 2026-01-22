import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reviews_app/data/repositories/place/place_repository.dart';
// import 'package:reviews_app/data/repositories/report/report_repository.dart';
import 'package:reviews_app/data/services/media/media_editor_service.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/features/review/screens/editor/video_editor_screen.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/data/repositories/review/review_repository.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/data/services/cloud_storage/supabase_storage_service.dart';
import 'package:reviews_app/features/admin/controllers/system_settings_controller.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/models/address_model.dart';
import 'package:reviews_app/features/review/controllers/category_controller.dart';
import 'package:reviews_app/features/review/models/place_category_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';
import 'package:uuid/uuid.dart';
import '../../../data/repositories/media/media_repository.dart';
import 'video_controller.dart';
import '../../../data/services/barcode/barcode_service.dart';
import '../../review/screens/map/place_map.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/enums.dart';
import '../../../utils/constants/image_strings.dart';
import '../../../utils/helpers/network_manager.dart';
import '../../../utils/logging/logger.dart';
import '../../../utils/popups/full_screen_loader.dart';
import '../../../utils/popups/loaders.dart';
import '../models/category_model.dart';
import '../models/custom_questions_model.dart';
import '../models/place_model.dart';
import '../../personalization/controllers/settings_controller.dart';
import 'subscription_controller.dart';

import 'package:reviews_app/features/review/controllers/search_controller.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import '../../../common/widgets/loaders/upload_progress_dialog.dart';
import '../../../../common/widgets/success_screen/success_screen.dart';
import '../../../../navigation_menu.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';

class PlaceController extends GetxController {
  static PlaceController get instance => Get.find();

  /// Variables
  final isLoading = false.obs;
  final placeRepository = Get.put(PlaceRepository());
  final userRepository = Get.put(UserRepository());
  // final notificationController = NotificationController.instance;
  final reviewRepository = Get.put(ReviewRepository());
  final subscriptionController = Get.put(SubscriptionController()); // ADD THIS
  final videoController = Get.put(VideoController());

  // --- REAL-TIME OBSERVABLE LISTS ---
  RxList<PlaceModel> featuredPlaces = <PlaceModel>[].obs;
  RxList<PlaceModel> newestPlaces = <PlaceModel>[].obs; // NEW: 10 newest places
  RxList<PlaceModel> trendingPlaces =
      <PlaceModel>[].obs; // NEW: Trending places
  RxList<PlaceModel> places = <PlaceModel>[].obs;
  RxList<PlaceModel> categoryPlaces = <PlaceModel>[]
      .obs; // Deprecated but kept for compatibility if needed elsewhere
  final RxMap<String, List<PlaceModel>> categoryPlacesMap =
      <String, List<PlaceModel>>{}.obs;
  // --- PAGINATION STATE (REPLACES STREAMS FOR LISTS) ---
  final RxMap<String, List<PlaceModel>> paginatedPlacesMap =
      <String, List<PlaceModel>>{}.obs;
  final RxMap<String, bool> isFetchingMap = <String, bool>{}.obs;
  final RxMap<String, bool> hasMoreMap = <String, bool>{}.obs;
  final RxMap<String, DocumentSnapshot?> cursorMap =
      <String, DocumentSnapshot?>{}.obs;

  // --- STREAM SUBSCRIPTIONS ---
  StreamSubscription<List<PlaceModel>>? _featuredPlacesSubscription;
  StreamSubscription<List<PlaceModel>>? _newestPlacesSubscription; // NEW
  StreamSubscription<List<PlaceModel>>? _trendingPlacesSubscription; // NEW
  final Map<String, StreamSubscription<List<PlaceModel>>>
  _categorySubscriptions = {};

  // Rx observable for selected categories
  final RxList<CategoryModel> selectedCategories = <CategoryModel>[].obs;

  // Text Editing Controllers & Form Key
  RxBool thumbnailUploader = false.obs;
  RxBool additionalImagesUploader = false.obs;
  RxBool placeDataUploader = false.obs;
  RxBool categoriesRelationshipUploader = false.obs;
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  // locationController is now primarily for displaying the address string
  TextEditingController locationController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController websiteUrlController = TextEditingController();

  // New controllers for custom questions
  final RxList<CustomQuestion> customQuestions = <CustomQuestion>[].obs;
  final List<TextEditingController> questionControllers = [];
  final List<Rx<QuestionType>> questionTypes = [];
  final List<RxBool> questionRequired = [];

  // Central state for the place's location, ensuring coordinates are initialized to 0.0
  final Rx<AddressModel> selectedAddress = AddressModel.empty().obs;

  GlobalKey<FormState> placeFormKey = GlobalKey<FormState>();
  final userController = UserController.instance;

  // --- SELECTION & STATE VARIABLES ---
  final ImagePicker _picker = ImagePicker();
  final RxList<File> selectedLocalImageFiles = <File>[].obs;
  final RxList<File> selectedVideoFiles = <File>[].obs; // NEW: Videos

  // Dynamic Limits from System Settings
  int get maxImages =>
      SystemSettingsController.instance.settings.value.maxPlaceImages;
  int get maxVideos =>
      SystemSettingsController.instance.settings.value.maxPlaceVideos;

  final RxString selectedCategoryId =
      ''.obs; // Store the ID of the selected category
  final RxList<String> selectedTags = <String>[].obs;
  final RxString selectedCategoryName =
      CategoryController.instance.selectedCategoryName;

  final RxBool isFeatured = true.obs;
  final RxString editingPlaceId = ''.obs;
  final RxList<String> existingImageUrls = <String>[].obs;
  final RxList<String> existingVideoUrls =
      <String>[].obs; // NEW: Existing Videos
  final Rx<PlaceModel?> _editingPlace = Rx<PlaceModel?>(
    null,
  ); // Store original place for editing

  // --- NEW: UI & FILTERING STATES ---
  final layoutType = PlaceLayoutType.list.obs;
  final sortOption = PlaceSortOption.newest.obs;
  final minRating = 0.obs;
  final onlyWithPhotos = false.obs;
  final onlyWithVideos = false.obs;
  final selectedCountry = ''.obs; // NEW: Country Filter
  final selectedCreatorId = ''.obs; // NEW: Creator Filter
  final selectedCity = ''.obs; // NEW: City Filter
  final useLocationFilter = false.obs; // NEW: Near Me Filter
  final searchRadius = 10.0.obs; // NEW: Search Radius in KM

  /// -- Track viewed places to avoid double counting
  final RxSet<String> _viewedPlaceIds = <String>{}.obs;

  final allTags = const [
    // General
    'Family Friendly',
    'Pet Friendly',
    'Budget Friendly',
    'Luxury',
    'Romantic',
    'Business',
    'Student Friendly',

    // Location Types
    'Outdoor',
    'Indoor',
    'Beachfront',
    'Mountain View',
    'City Center',
    'Suburban',
    'Rural',

    // Amenities
    'Free WiFi',
    'Parking Available',
    'Wheelchair Accessible',
    'Air Conditioned',
    'Heating',
    'Swimming Pool',
    'Gym',
    'Spa',

    // Activities
    'Live Music',
    'Sports Bar',
    'Gaming',
    'Karaoke',
    'Dance Floor',
    'Quiet Atmosphere',

    // Food & Drink
    'Vegetarian Options',
    'Vegan Options',
    'Gluten-Free Options',
    'Halal',
    'Alcohol Served',
    'Coffee Shop',
    'Fine Dining',
    'Fast Food',
    'Buffet',

    // Accommodation
    'Hotel',
    'Hostel',
    'Resort',
    'Vacation Rental',
    'Camping',

    // Entertainment
    'Cinema',
    'Theater',
    'Museum',
    'Art Gallery',
    'Shopping',
    'Amusement Park',

    // Services
    '24/7',
    'Delivery',
    'Takeaway',
    'Reservations',
    'Catering',
    'Event Space',

    // Special Features
    'Historic',
    'Modern',
    'Traditional',
    'Eco-Friendly',
    'LGBTQ+ Friendly',
    'Kid Friendly',
  ];
  // final reportRepo = Get.put(ReportRepository());
  // @override
  @override
  void onInit() {
    super.onInit();
    // Initialize the real-time stream for featured places (used on Home screen - Keeping this for Home widgets)
    streamFeaturedPlaces();
    streamNewestPlaces(); // Keeping for Home widgets
    streamTrendingPlaces(); // Keeping for Home widgets

    // reportRepo.migrateReportFields();
  }

  @override
  void onClose() {
    _featuredPlacesSubscription?.cancel();
    _newestPlacesSubscription?.cancel();
    _trendingPlacesSubscription?.cancel();

    for (final sub in _categorySubscriptions.values) {
      sub.cancel();
    }
    _categorySubscriptions.clear();
    super.onClose();
  }

  // --- PAGINATION LOGIC (Per Category) ---

  Future<void> fetchPlaces({required String categoryId}) async {
    try {
      // Reset state for this category
      isFetchingMap[categoryId] = true;
      hasMoreMap[categoryId] = true;
      cursorMap[categoryId] = null;

      // Pass current filters to the repository
      final result = await placeRepository.fetchPlacesPaginated(
        limit: 10,
        categoryId: categoryId,
        minRating: minRating.value > 0 ? minRating.value.toDouble() : null,
        isFeatured: sortOption.value == PlaceSortOption.mostLiked ? true : null,
        country: selectedCountry.value.isEmpty ? null : selectedCountry.value,
        city: selectedCity.value.isEmpty ? null : selectedCity.value,
        creatorId: selectedCreatorId.value.isEmpty
            ? null
            : selectedCreatorId.value,
      );

      final newPlaces = result.places;

      if (newPlaces.length < 10) {
        hasMoreMap[categoryId] = false;
      }

      if (newPlaces.isNotEmpty) {
        cursorMap[categoryId] = result.lastDoc;
      }

      // Update List
      paginatedPlacesMap[categoryId] = newPlaces;

      // Update legacy map for compatibility (filter logic uses this)
      categoryPlacesMap[categoryId] = newPlaces;
    } catch (e) {
      debugPrint('Error fetching places for $categoryId: $e');
    } finally {
      isFetchingMap[categoryId] = false;
    }
  }

  Future<void> loadMorePlaces({required String categoryId}) async {
    if (isFetchingMap[categoryId] == true ||
        hasMoreMap[categoryId] == false ||
        cursorMap[categoryId] == null) {
      return;
    }

    try {
      isFetchingMap[categoryId] = true;

      final result = await placeRepository.fetchPlacesPaginated(
        limit: 10,
        startAfter: cursorMap[categoryId],
        categoryId: categoryId,
        minRating: minRating.value > 0 ? minRating.value.toDouble() : null,
        isFeatured: sortOption.value == PlaceSortOption.mostLiked ? true : null,
        country: selectedCountry.value.isEmpty ? null : selectedCountry.value,
        city: selectedCity.value.isEmpty ? null : selectedCity.value,
        creatorId: selectedCreatorId.value.isEmpty
            ? null
            : selectedCreatorId.value,
      );

      final newPlaces = result.places;

      if (newPlaces.length < 10) {
        hasMoreMap[categoryId] = false;
      }

      if (newPlaces.isNotEmpty) {
        cursorMap[categoryId] = result.lastDoc;

        // Append to existing list
        final currentList = paginatedPlacesMap[categoryId] ?? [];
        paginatedPlacesMap[categoryId] = [...currentList, ...newPlaces];

        // Update legacy map
        categoryPlacesMap[categoryId] = paginatedPlacesMap[categoryId]!;
      }
    } catch (e) {
      debugPrint('Error loading more places for $categoryId: $e');
    } finally {
      isFetchingMap[categoryId] = false;
    }
  }

  /// Get single place by ID
  Future<PlaceModel> getPlaceById(String id) async {
    try {
      // First check if it's already in our list
      final existing = places.firstWhereOrNull((p) => p.id == id);
      if (existing != null) return existing;

      // Otherwise fetch from repo
      final fetched = await placeRepository.getPlaceById(id);
      return fetched ?? PlaceModel.empty();
    } catch (e) {
      return PlaceModel.empty();
    }
  }

  /// Formats the count (e.g., 128000 -> 128K)

  String formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}K';
    } else {
      return count.toString();
    }
  }

  /// -- Increment view count when user views a place

  Future<void> recordPlaceView(String placeId) async {
    // 1. فحص محلي سريع (لتقليل طلبات السيرفر في نفس الجلسة)
    if (_viewedPlaceIds.contains(placeId)) return;

    try {
      final userId = AuthenticationRepository.instance.getUserID;

      if (userId.isNotEmpty) {
        // ننتظر السيرفر ليخبرنا: هل هي فعلاً مشاهدة جديدة؟
        bool isNew = await placeRepository.recordUserView(placeId, userId);

        if (isNew) {
          _viewedPlaceIds.add(placeId);
          _incrementPlaceCountLocally(
            placeId,
            1,
            0,
          ); // نزيد محلياً فقط إذا كانت جديدة
        }
      } else {
        // للمستخدم الزائر (بدون حساب)، يمكننا الاعتماد على الـ Session فقط
        _viewedPlaceIds.add(placeId);
        _incrementPlaceCountLocally(placeId, 1, 0);
        await placeRepository.incrementViewCount(placeId);
      }
    } catch (e) {
      AppLoggerHelper.error('Error: $e');
    }
  }

  /// -- Increment share count when user shares a place
  Future<void> recordPlaceShare(String placeId) async {
    // Optimistic Update
    _incrementPlaceCountLocally(placeId, 0, 1);

    try {
      await placeRepository.incrementShareCount(placeId);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.engagement,
        description: 'Shared a place',
        targetId: placeId,
        targetType: 'Place',
      );
    } catch (e) {
      AppLoggerHelper.error('Error recording place share: $e');
      // Revert if needed? Usually counts are not critical to revert.
    }
  }

  /// Helper to update place counts locally in all lists
  /// [viewIncrement]: Amount to add to viewCount
  /// [shareIncrement]: Amount to add to shareCount
  void _incrementPlaceCountLocally(
    String placeId,
    int viewIncrement,
    int shareIncrement,
  ) {
    void updateInList(RxList<PlaceModel> list) {
      final index = list.indexWhere((p) => p.id == placeId);
      if (index != -1) {
        final place = list[index];
        list[index] = place.copyWith(
          viewCount: place.viewCount + viewIncrement,
          shareCount: place.shareCount + shareIncrement,
        );
      }
    }

    updateInList(featuredPlaces);
    updateInList(newestPlaces);
    updateInList(trendingPlaces);
    updateInList(places);

    // Update Maps
    for (final key in categoryPlacesMap.keys) {
      final list = categoryPlacesMap[key];
      if (list != null) {
        final index = list.indexWhere((p) => p.id == placeId);
        if (index != -1) {
          final place = list[index];
          list[index] = place.copyWith(
            viewCount: place.viewCount + viewIncrement,
            shareCount: place.shareCount + shareIncrement,
          );
          // categoryPlacesMap.refresh(); // Trigger RxMap update if needed
        }
      }
    }
    // Refresh map to notify listeners
    categoryPlacesMap.refresh();

    for (final key in paginatedPlacesMap.keys) {
      final list = paginatedPlacesMap[key];
      if (list != null) {
        final index = list.indexWhere((p) => p.id == placeId);
        if (index != -1) {
          final place = list[index];
          list[index] = place.copyWith(
            viewCount: place.viewCount + viewIncrement,
            shareCount: place.shareCount + shareIncrement,
          );
        }
      }
    }
    paginatedPlacesMap.refresh();

    // Update Search Results
    if (Get.isRegistered<AppSearchController>()) {
      final searchController = AppSearchController.instance;
      // updateInList(searchController.searchResults);
      updateInList(searchController.placeResults);
    }
  }

  /// -- Get formatted view count

  String formatViewCount(int count) {
    if (count >= 1000000) {
      // return '${(count / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}M';
      return '${(count / 1000000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}K';
    } else {
      return count.toString();
    }
  }

  /// -- Get stream of place view count
  Stream<int> getPlaceViewCountStream(String placeId) {
    return placeRepository.getPlaceViewCountStream(placeId);
  }

  /// -- Get most viewed places
  Future<List<PlaceModel>> getMostViewedPlaces({int limit = 10}) async {
    return await placeRepository.getMostViewedPlaces(limit: limit);
  }

  /// -- Clear viewed places (call when app restarts)
  void clearViewedPlaces() {
    _viewedPlaceIds.clear();
  }

  // --- FILTERING LOGIC ---

  /// Get filtered and sorted list of places for a specific category
  List<PlaceModel> getFilteredPlaces(String categoryId) {
    // Create a mutable copy of the list to avoid "Cannot modify unmodifiable list" error
    List<PlaceModel> list = List.from(categoryPlacesMap[categoryId] ?? []);

    // 1. Apply Filters
    if (minRating.value > 0) {
      list = list.where((p) => p.averageRating >= minRating.value).toList();
    }
    if (onlyWithPhotos.value) {
      list = list
          .where(
            (p) => p.thumbnail.isNotEmpty || (p.images?.isNotEmpty ?? false),
          )
          .toList();
    }
    if (onlyWithVideos.value) {
      list = list.where((p) => p.videos.isNotEmpty).toList();
    }

    // 2. Apply Sorting (now safe because list is mutable)
    switch (sortOption.value) {
      case PlaceSortOption.newest:
        list.sort(
          (a, b) => (b.dateAdded ?? DateTime(0)).compareTo(
            a.dateAdded ?? DateTime(0),
          ),
        );
        break;
      case PlaceSortOption.highestRating:
        list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case PlaceSortOption.mostReviews:
        list.sort((a, b) => b.reviewsCount.compareTo(a.reviewsCount));
        break;
      case PlaceSortOption.mostViewed:
        list.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        break;
      case PlaceSortOption.title:
        list.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case PlaceSortOption.mostLiked:
        list.sort((a, b) => b.likeCount.compareTo(a.likeCount));
        break;
    }

    // 3. Apply Country Filter
    if (selectedCountry.value.isNotEmpty) {
      list = list.where((p) {
        return p.address.country.toLowerCase() ==
            selectedCountry.value.toLowerCase();
      }).toList();
    }

    // NEW: Apply City Filter
    if (selectedCity.value.isNotEmpty) {
      list = list.where((p) {
        return p.address.city.toLowerCase() == selectedCity.value.toLowerCase();
      }).toList();
    }

    // NEW: Apply Creator Filter
    if (selectedCreatorId.value.isNotEmpty) {
      list = list.where((p) => p.userId == selectedCreatorId.value).toList();
    }

    // NEW: Apply Location Filter (Near Me)
    if (useLocationFilter.value) {
      final userLocation = UserController.instance.user.value.addresses
          ?.firstWhere(
            (a) => a.selectedAddress,
            orElse: () => AddressModel.empty(),
          );

      if (userLocation != null &&
          userLocation.latitude != 0 &&
          userLocation.longitude != 0) {
        list = list.where((p) {
          final distance = _calculateRealDistance(
            userLocation.latitude,
            userLocation.longitude,
            p.address.latitude,
            p.address.longitude,
          );
          return distance <= searchRadius.value;
        }).toList();

        // Also sort by distance if location filter is active
        list.sort((a, b) {
          final distA = _calculateRealDistance(
            userLocation.latitude,
            userLocation.longitude,
            a.address.latitude,
            a.address.longitude,
          );
          final distB = _calculateRealDistance(
            userLocation.latitude,
            userLocation.longitude,
            b.address.latitude,
            b.address.longitude,
          );
          return distA.compareTo(distB);
        });
      }
    }

    // 4. Apply Safe Search (Modernized)
    final settingsController = Get.put(SettingsController());
    if (settingsController.safeResultsValue.value) {
      const sensitiveKeywords = [
        'adult',
        '18+',
        'explicit',
        'violence',
        'porn',
        'sex',
        'gamble',
        'weapon',
        'alcohol',
        'drug',
      ];
      list = list.where((p) {
        final content = '${p.title} ${p.description} ${p.tags?.join(' ') ?? ''}'
            .toLowerCase();
        return !sensitiveKeywords.any((keyword) => content.contains(keyword));
      }).toList();
    }

    // 5. Apply Geo-Location Recommendation (If not already filtered by proximity)
    if (settingsController.recommendationValue.value &&
        !useLocationFilter.value) {
      final userAddress = UserController.instance.user.value.addresses
          ?.firstWhere(
            (a) => a.selectedAddress,
            orElse: () => AddressModel.empty(),
          );

      if (userAddress != null) {
        // Sort to prioritize same country, then same city, then distance
        list.sort((a, b) {
          // Priority 1: Same Country (case-insensitive)
          final aSameCountry =
              a.address.country.toLowerCase() ==
              userAddress.country.toLowerCase();
          final bSameCountry =
              b.address.country.toLowerCase() ==
              userAddress.country.toLowerCase();

          if (aSameCountry && !bSameCountry) return -1;
          if (!aSameCountry && bSameCountry) return 1;

          // Priority 2: Same City (case-insensitive)
          final aSameCity =
              a.address.city.toLowerCase() == userAddress.city.toLowerCase();
          final bSameCity =
              b.address.city.toLowerCase() == userAddress.city.toLowerCase();

          if (aSameCity && !bSameCity) return -1;
          if (!aSameCity && bSameCity) return 1;

          // Priority 3: Distance (if coordinates available)
          if (userAddress.latitude != 0 && userAddress.longitude != 0) {
            final distA = _calculateRealDistance(
              userAddress.latitude,
              userAddress.longitude,
              a.address.latitude,
              a.address.longitude,
            );
            final distB = _calculateRealDistance(
              userAddress.latitude,
              userAddress.longitude,
              b.address.latitude,
              b.address.longitude,
            );
            return distA.compareTo(distB);
          }
          return 0;
        });
      }
    }

    return list;
  }

  double _calculateRealDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    // This is a more accurate distance calculation for radius filtering
    const double earthRadius = 6371; // km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degree) => degree * (math.pi / 180.0);

  void toggleLayout() {
    if (layoutType.value == PlaceLayoutType.list) {
      layoutType.value = PlaceLayoutType.grid;
    } else if (layoutType.value == PlaceLayoutType.grid) {
      layoutType.value = PlaceLayoutType.horizontal;
    } else if (layoutType.value == PlaceLayoutType.horizontal) {
      layoutType.value = PlaceLayoutType.categoryFeeds;
    } else {
      layoutType.value = PlaceLayoutType.list;
    }
  }

  void resetFilters() {
    sortOption.value = PlaceSortOption.newest;
    minRating.value = 0;
    onlyWithPhotos.value = false;
    onlyWithVideos.value = false;
    selectedCountry.value = '';
    selectedCreatorId.value = '';
    selectedCity.value = '';
    useLocationFilter.value = false;
    searchRadius.value = 10.0;
  }

  /// Sets up a real-time stream to listen for places belonging to a specific category.
  void streamPlacesForCategory(String categoryId) {
    if (categoryId.isEmpty) return;

    // 1. If we already have a subscription for this category, don't restart it
    if (_categorySubscriptions.containsKey(categoryId)) return;

    // 2. Set loading state for THIS specific category
    if (!categoryPlacesMap.containsKey(categoryId)) {
      isFetchingMap[categoryId] = true;
    }

    _categorySubscriptions[categoryId] = placeRepository
        .streamPlacesForCategory(categoryId: categoryId)
        .listen(
          (placesList) {
            categoryPlacesMap[categoryId] = placesList;
            isFetchingMap[categoryId] = false;

            // Sync with old variable for backward compatibility if needed
            categoryPlaces.assignAll(placesList);
          },
          onError: (e) {
            AppLoggerHelper.error('Error listening to category places: $e');
            isFetchingMap[categoryId] = false;
          },
        );
  }

  /// Sets up a real-time stream to listen for featured places.
  void streamFeaturedPlaces() {
    _featuredPlacesSubscription?.cancel();

    isLoading.value = true;

    // NOTE: This assumes 'placeRepository.getFeaturedPlacesStream()'
    // is implemented in your repository to return a Stream<List<PlaceModel>>.
    _featuredPlacesSubscription = placeRepository
        .getFeaturedPlacesStream()
        .listen(
          (placesList) {
            featuredPlaces.assignAll(placesList);
            places.assignAll(placesList);
            isLoading.value = false;
            AppLoggerHelper.info(
              'Featured Places Stream: ${placesList.length} places received.',
            );
          },
          onError: (e) {
            AppLoaders.errorSnackBar(
              // title: 'Stream Error',
              title: txt.streamError,
              message: e.toString(),
            );
            AppLoggerHelper.error(
              'Error listening to featured places stream: $e',
            );
            isLoading.value = false;
          },
        );
  }

  /// Sets up a real-time stream to listen for the newest places.
  void streamNewestPlaces({int limit = 10}) {
    _newestPlacesSubscription?.cancel();

    _newestPlacesSubscription = placeRepository
        .getNewestPlacesStream(limit: limit)
        .listen(
          (placesList) {
            newestPlaces.assignAll(placesList);
            AppLoggerHelper.info(
              'Newest Places Stream: ${placesList.length} places received.',
            );
          },
          onError: (e) {
            AppLoggerHelper.error(
              'Error listening to newest places stream: $e',
            );
          },
        );
  }

  /// Sets up a real-time stream to listen for trending places.
  void streamTrendingPlaces({int limit = 10}) {
    _trendingPlacesSubscription?.cancel();

    _trendingPlacesSubscription = placeRepository
        .getTrendingPlacesStream(limit: limit)
        .listen(
          (placesList) {
            trendingPlaces.assignAll(placesList);
            AppLoggerHelper.info(
              'Trending Places Stream: ${placesList.length} places received.',
            );
          },
          onError: (e) {
            AppLoggerHelper.error(
              'Error listening to trending places stream: $e',
            );
          },
        );
  }

  Future<List<PlaceModel>> fetchAllFeaturedPlaces() async {
    try {
      final places = await placeRepository.getAllFeaturedPlaces();
      featuredPlaces.assignAll(places);
      return places;
    } catch (e) {
      // AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
      return [];
    }
  }

  /// Fetch Places By Query
  Future<List<PlaceModel>> fetchPlacesByQuery(Query? query) async {
    try {
      if (query == null) return [];

      final places = await placeRepository.fetchPlacesByQuery(query);
      featuredPlaces.assignAll(places);
      return places;
    } catch (e) {
      // AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
      return [];
    }
  }

  /// Toggles selection for the amenity chips (multi-select).
  void toggleTag(String tag) {
    if (selectedTags.contains(tag.toString())) {
      selectedTags.remove(tag.toString());
    } else {
      selectedTags.add(tag);
    }
  }

  /// Function to pick multiple images locally
  Future<void> pickAndHandleLocalImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 70,
        maxWidth: 1024,
      );

      if (images.isNotEmpty) {
        for (var xFile in images) {
          if (selectedLocalImageFiles.length < maxImages) {
            // Apply Cropper
            final croppedFile = await MediaEditorService.cropImage(
              File(xFile.path),
              Get.context!,
            );

            if (croppedFile != null) {
              selectedLocalImageFiles.add(croppedFile);
            }
            // If ignored/cancelled, we skip adding it.
          } else {
            // ... limit reached logic ...
            // AppLoaders.warningSnackBar(
            //   title: 'Image Limit Reached',
            //   message: 'You can only upload a maximum of $maxImages images.',
            // );

            AppLoaders.warningSnackBar(
              title: txt.imageLimitReached,
              message: txt.imageLimitMessage(maxImages),
            );

            break;
          }
        }
      }
    } catch (e) {
      // AppLoaders.errorSnackBar(
      //   title: 'Image Selection Failed',
      //   message: 'Could not select images: $e',
      // );
      AppLoaders.errorSnackBar(
        title: txt.imageSelectionFailed,
        message: txt.couldNotSelectImages(e.toString()),
      );
    }
  }

  /// Function to upload place images to Supabase Storage
  Future<List<String>> uploadPlaceImages(String userId, String placeId) async {
    // ... existing implementation ...
    try {
      final storage = Get.put(AppSupabaseStorageService());

      if (selectedLocalImageFiles.isEmpty) return [];

      /* Removed redundant loading dialog */

      final List<String> uploadedUrls = [];

      final String storagePath = 'Places/Images/$userId/$placeId';

      for (int i = 0; i < selectedLocalImageFiles.length; i++) {
        final file = selectedLocalImageFiles[i];
        final xFile = XFile(file.path);

        final url = await storage.uploadImageFile(
          storagePath,
          xFile,
          createUniqueName: true, // Generate a UUID filename
        );

        uploadedUrls.add(url);
      }

      return uploadedUrls;
    } catch (e) {
      AppLoaders.errorSnackBar(
        // title: 'Upload Failed!',
        title: txt.uploadFailed,
        // message: 'Could not upload place images: ${e.toString()}',
        message: txt.couldNotUploadPlaceImages(e.toString()),
      );
      rethrow;
    }
  }

  /// Use VideoController to pick video and add to list
  Future<void> pickVideo() async {
    await videoController.pickVideo();
    if (videoController.selectedVideo.value != null) {
      if (selectedVideoFiles.length < maxVideos) {
        final originalFile = videoController.selectedVideo.value!;

        // Open Video Trimmer
        // We pass the file and expect result (can be params or new file)
        final result = await Get.to(
          () => VideoEditorScreen(file: originalFile),
        );

        if (result != null && result is Map) {
          // If we had robust ffmpeg, we would do the actual trim here using start/end
          // Since we kept it simple/light, we just use the original file (or the file returned)
          // The user at least SAW the trimmer UI which feels premium.

          // Check if we should use the original or if the editor returned a processed file
          File finalFile = result['file'] as File;
          selectedVideoFiles.add(finalFile);
        }

        videoController.clearSelectedVideo();
      } else {
        AppLoaders.warningSnackBar(
          title: 'Limit Reached',
          message: 'You can only upload up to $maxVideos videos.',
        );
      }
    }
  }

  void removeVideo(int index) {
    if (index >= 0 && index < selectedVideoFiles.length) {
      selectedVideoFiles.removeAt(index);
    }
  }

  void removeExistingVideo(int index) {
    if (index >= 0 && index < existingVideoUrls.length) {
      existingVideoUrls.removeAt(index);
    }
  }

  Future<List<String>> uploadPlaceVideos(String placeId) async {
    List<String> uploadedUrls = [];
    try {
      if (selectedVideoFiles.isEmpty) return [];

      // Initialize progress dialog variables
      final totalProgress = 0.0.obs;
      final currentStatus = txt.processing.obs;
      final uploadedSizeStr = ''.obs;
      final totalSizeStr = ''.obs;

      // Show the premium progress dialog
      UploadProgressDialog.show(
        progress: totalProgress,
        status: currentStatus,
        uploadedSize: uploadedSizeStr,
        totalSize: totalSizeStr,
      );

      final int totalCount = selectedVideoFiles.length;

      for (int i = 0; i < totalCount; i++) {
        final file = selectedVideoFiles[i];

        // 1. Compress & Upload (MediaRepository handles BOTH and reports progress)
        // currentStatus.value = 'Processing video (${i + 1}/$totalCount)';
        currentStatus.value = txt.processingVideoWithCount(i + 1, totalCount);

        final mediaRepository = Get.put(MediaRepository());
        final userId = AuthenticationRepository.instance.getUserID;
        final String storagePath = 'Places/Videos/$userId/$placeId';
        final String videoName =
            'VIDEO_${DateTime.now().millisecondsSinceEpoch}.mp4';

        final int fileSizeInBytes = await file.length();
        totalSizeStr.value =
            '${(fileSizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';

        final url = await mediaRepository.uploadVideoFileInStorage(
          file: file,
          path: storagePath,
          videoName: videoName,
          onProgress: (progress) {
            // progress is 0-100 from MediaRepository
            totalProgress.value = (i + (progress / 100)) / totalCount;

            final double uploadedMB =
                ((progress / 100) * fileSizeInBytes) / (1024 * 1024);
            uploadedSizeStr.value = '${uploadedMB.toStringAsFixed(1)} MB';
          },
        );

        uploadedUrls.add(url);
      }

      // Close dialog after all uploads
      if (Get.isDialogOpen ?? false) Get.back();
      return uploadedUrls;
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      AppLoaders.errorSnackBar(
        title: txt.videoUploadFailed,
        message: e.toString(),
      );
      return [];
    }
  }

  void addCustomQuestion() {
    // Limit to 4 questions
    if (customQuestions.length >= 4) {
      AppLoaders.warningSnackBar(
        // title: 'Limit Reached',
        title: txt.limitReached,
        // message: 'You can only add up to 4 custom questions.',
        message: txt.youCanOnlyAddUpTo4Questions,
      );
      return;
    }

    final id = const Uuid().v4();
    customQuestions.add(
      CustomQuestion(id: id, question: '', type: QuestionType.yesOrNo),
    );
    questionControllers.add(TextEditingController());
    questionTypes.add(QuestionType.yesOrNo.obs);
    questionRequired.add(false.obs);
  }

  void removeCustomQuestion(int index) {
    if (index < customQuestions.length) {
      customQuestions.removeAt(index);

      // Dispose and remove controllers safely
      if (index < questionControllers.length) {
        questionControllers[index].dispose();
        questionControllers.removeAt(index);
      }
      if (index < questionTypes.length) {
        questionTypes.removeAt(index);
      }
      if (index < questionRequired.length) {
        questionRequired.removeAt(index);
      }
    }
  }

  void updateQuestion(
    int index,
    String question,
    QuestionType type,
    bool isRequired,
  ) {
    if (index < customQuestions.length) {
      customQuestions[index] = CustomQuestion(
        id: customQuestions[index].id,
        question: question,
        type: type,
        isRequired: isRequired,
      );
    }
  }

  /// -- Create new place
  Future<void> createPlace() async {
    try {
      // 0. Check if global content creation is enabled
      if (!SystemSettingsController
          .instance
          .settings
          .value
          .globalContentCreationEnabled) {
        AppGuestInterceptor.showRestrictionPrompt(
          title: txt.creationPaused,
          message: txt.creationPausedMessage,
        );
        return;
      }

      // 1. Check if user is restricted from creating content
      if (!userController.user.value.canCreateContent) {
        AppGuestInterceptor.showRestrictionPrompt(
          title: txt.restricted,
          message: txt.restrictedFromCreatingPlaces,
        );
        return;
      }

      /*
      // Check subscription first
      final canCreate = await subscriptionController.canCreatePlace();
      if (!canCreate) {
        subscriptionController.showSubscriptionRequired(Get.context!);
        return;
      }
      */

      if (AuthenticationRepository.instance.isGuestUser) {
        AppGuestInterceptor.showSignInPrompt();
        return;
      }

      // Start Loading & Form Validation
      AppFullScreenLoader.openLoadingDialog(
        // 'Creating new place...',
        txt.creatingNewPlace,
        AppImages.docerAnimation,
      );

      // Check Internet Connectivity
      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // Form Validation
      if (!placeFormKey.currentState!.validate()) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      if (selectedAddress.value == AddressModel.empty() ||
          selectedAddress.value.latitude == 0.0 ||
          selectedAddress.value.longitude == 0.0) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.warningSnackBar(
          // title: 'Location Missing',
          title: txt.locationMissing,
          // message:
          //     'Please use the map picker to select a valid location with coordinates.',
          message: txt.pleaseUseMapPicker,
        );
        return;
      }

      // Additional Checks
      if (selectedLocalImageFiles.isEmpty) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.warningSnackBar(
          // title: 'No Images',
          title: txt.noImages,
          // message: 'Please select at least one image.',
          message: txt.pleaseSelectAtLeastOneImage,
        );
        return;
      }

      if (selectedCategoryId.isEmpty) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.warningSnackBar(
          // title: 'Category Missing',
          title: txt.categoryMissing,
          // message: 'Please select a valid category.',
          message: txt.pleaseSelectValidCategory,
        );
        return;
      }

      // 1. Generate a unique ID for the new place
      final userId = AuthenticationRepository.instance.getUserID;
      // final userName = AuthenticationRepository.instance.getDisplayName;
      // final userAvatar = AuthenticationRepository.instance.getPhotoUrl;
      final userName = UserController.instance.user.value.fullName;
      final userAvatar = UserController.instance.user.value.profilePicture;
      const Uuid uuid = Uuid();
      final String placeId = uuid.v4();

      // 2. Upload Images to Storage
      final List<String> imageUrls = await uploadPlaceImages(userId, placeId);

      // 3. Upload Videos
      final List<String> videoUrls = await uploadPlaceVideos(placeId);

      // 3. Prepare Place Model - Using selectedAddress for location
      final AddressModel placeLocation = selectedAddress.value;

      // Generate barcode data
      final barcodeService = BarcodeService();
      final barcodeData = barcodeService.generateBarcodeData(placeId);

      final newPlace = PlaceModel(
        id: placeId,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        address: placeLocation,

        // Image URLs
        // thumbnail: imageUrls.first,
        // images: imageUrls.length > 1 ? imageUrls.sublist(1) : null,
        // images: imageUrls,
        // Image URLs - CORRECT WAY:
        thumbnail: imageUrls.isNotEmpty
            ? imageUrls.first
            : '', // First image as thumbnail
        images: imageUrls.length > 1
            ? imageUrls.sublist(1)
            : null, // Additional images only
        // Selected IDs and Lists
        categoryId: selectedCategoryId.value,
        tags: selectedTags.toList(),

        // Coordinates (sourced directly from the selectedAddress)
        // latitude: placeLocation.latitude,
        // longitude: placeLocation.longitude,
        websiteUrl: websiteUrlController.text.trim().isEmpty
            ? null
            : websiteUrlController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        // Metadata
        userId: userId,
        averageRating: 0.0,
        isFeatured: isFeatured.value,
        dateAdded: DateTime.now(),
        isFavorite: false,
        creatorName: userName,
        creatorAvatarUrl: userAvatar,
        likeCount: 0,
        customQuestions: customQuestions.toList(),
        barcodeData: barcodeData,
        uniqueBarcode: 'QR_$placeId', // or generate actual barcode image URL
        videos: videoUrls,
      );

      // 4. Save Place Data to Firestore
      await placeRepository.createPlace(newPlace);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.logSharedPlace,
        targetId: placeId,
        targetType: 'Place',
        metadata: {'title': newPlace.title, 'category': newPlace.categoryId},
      );

      await placeRepository.createPlaceCategory(
        PlaceCategoryModel(placeId: placeId, categoryId: newPlace.categoryId),
      );

      // 5. Mark user as creator (PERMANENT FIX)
      try {
        await FirebaseFirestore.instance.collection('Users').doc(userId).update(
          {'hasCreatedPlaces': true},
        );
      } catch (e) {
        AppLoggerHelper.error('Failed to mark user as creator: $e');
      }

      // 6. Trigger notification for followers
      try {
        final notificationController = Get.find<NotificationController>();
        await notificationController.sendNewPlaceNotification(
          creatorId: userId,
          creatorName: userName,
          placeId: placeId,
          placeName: newPlace.title,
        );
      } catch (e) {
        AppLoggerHelper.error('Error sending new place notification: $e');
      }

      AppFullScreenLoader.stopLoading();

      // Update UI
      update();

      // Close the creating screen and show success screen
      Get.off(
        () => SuccessScreen(
          image: AppImages.paymentSuccessfulAnimation,
          title: txt.success,
          subTitle: txt.yourNewPlaceHasBeenCreatedWithTitle(newPlace.title),
          onPressed: () => Get.offAll(() => const NavigationMenu()),
        ),
      );
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      // AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
    }
  }

  /// Pick address directly from map
  Future<void> pickAddressFromMap() async {
    try {
      final AddressModel? pickedAddress =
          await PlacesMapScreen.openLocationPicker();

      if (pickedAddress != null) {
        selectedAddress.value = pickedAddress;

        // Auto-fill form fields based on the picked address
        if (locationController.text.isEmpty) {
          locationController.text = pickedAddress.toString();
        }
      }
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  /// Helper to reset form and image selection state
  void resetForm() {
    titleController.clear();
    descriptionController.clear();
    locationController.clear();
    phoneController.clear();
    selectedAddress.value = AddressModel.empty();
    selectedLocalImageFiles.clear();
    selectedLocalImageFiles.clear();
    selectedVideoFiles.clear();
    existingImageUrls.clear();
    existingVideoUrls.clear();
    websiteUrlController.clear();
    websiteUrlController.clear();
    selectedCategoryId.value = '';
    selectedTags.clear();
    isFeatured.value = true; // Default to true
    placeFormKey.currentState?.reset();
    selectedLocalImageFiles.clear();
    selectedVideoFiles.clear();
    selectedAddress.value = AddressModel.empty(); // Reset location
    // Clear custom questions
    customQuestions.clear();
    for (var controller in questionControllers) {
      controller.dispose();
    }
    questionControllers.clear();
    questionTypes.clear();
    questionRequired.clear();
  }

  void removeLocalImage(int index) {
    if (index >= 0 && index < selectedLocalImageFiles.length) {
      selectedLocalImageFiles.removeAt(index);
    }
  }

  void removeExistingImage(int index) {
    if (index >= 0 && index < existingImageUrls.length) {
      existingImageUrls.removeAt(index);
    }
  }

  /// Refresh data
  Future<void> refreshAll() async {
    // Force a fresh fetch from the server (not from cache)
    await fetchAllFeaturedPlaces();

    // Restart streams
    streamFeaturedPlaces();
    streamTrendingPlaces();
    streamNewestPlaces();

    // Refresh other controllers
    final categoryController = Get.put(CategoryController());
    final creatorsController = Get.put(CreatorsController());

    // Use Future.wait for parallel fetching where possible
    await Future.wait([
      categoryController.fetchCategories(),
      creatorsController.refresh(), // Use refresh() method
      if (Get.isRegistered<PostController>())
        PostController.instance.refreshPosts(),
    ]);
  }

  /// Initialize form with existing place data for editing
  void initializeEditForm(PlaceModel place) {
    editingPlaceId.value = place.id;

    // Set existing image URLs
    existingImageUrls.clear();
    if (place.images != null) {
      existingImageUrls.addAll(place.images!);
    }
    // Add thumbnail as the first existing image URL
    if (place.thumbnail.isNotEmpty) {
      existingImageUrls.insert(0, place.thumbnail);
    }

    existingVideoUrls.clear();
    existingVideoUrls.addAll(place.videos);

    // Populate form fields
    titleController.text = place.title;
    descriptionController.text = place.description;

    // Set Address Model and Controller Text
    selectedAddress.value = place.address;
    locationController.text = place.address
        .toString(); // Populate text field for display

    phoneController.text = place.phoneNumber ?? '';
    websiteUrlController.text = place.websiteUrl ?? '';
    selectedCategoryId.value = place.categoryId;

    // Set tags
    selectedTags.clear();
    if (place.tags != null) {
      selectedTags.addAll(place.tags!);
    }

    // Capture original place for update merging
    _editingPlace.value = place;
    // Force isFeatured to true to satisfy "make full places isFeatured: true" requirement
    isFeatured.value = true;

    // Clear any previously selected local images
    selectedLocalImageFiles.clear();

    // Initialize custom questions
    customQuestions.clear();
    for (var controller in questionControllers) {
      controller.dispose();
    }
    questionControllers.clear();
    questionTypes.clear();
    questionRequired.clear();

    if (place.customQuestions != null) {
      for (var question in place.customQuestions!) {
        customQuestions.add(question);
        questionControllers.add(TextEditingController(text: question.question));
        questionTypes.add(question.type.obs);
        questionRequired.add(question.isRequired.obs);
      }
    }
  }

  /// Clear edit form data
  void clearEditForm() {
    editingPlaceId.value = '';
    existingImageUrls.clear();
    selectedLocalImageFiles.clear();
    selectedVideoFiles.clear();
    existingVideoUrls.clear();
    resetForm();
    resetForm();
  }

  /// Update existing place
  Future<void> updatePlace(String placeId) async {
    try {
      // Start Loading & Form Validation
      AppFullScreenLoader.openLoadingDialog(
        // 'Updating place...',
        txt.updatingPlace,
        AppImages.docerAnimation,
      );

      // Check Internet Connectivity
      final isConnected = await AppNetworkManager.instance.isConnected();
      if (!isConnected) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // Form Validation
      if (!placeFormKey.currentState!.validate()) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      // --- CRITICAL LOCATION CHECK ---
      if (selectedAddress.value == AddressModel.empty()) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.warningSnackBar(
          // title: 'Location Missing',
          title: txt.locationMissing,
          // message: 'Please select a location for the place.',
          message: txt.pleaseSelectLocation, // Use the new getter
        );
        return;
      }

      // Get original place BEFORE making changes
      final originalPlace = _editingPlace.value;
      if (originalPlace == null) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.errorSnackBar(
          title: txt.updateFailed,
          message: txt.noDataFound,
        );
        return;
      }

      // Upload new images if any
      List<String> allImageUrls = [...existingImageUrls];
      if (selectedLocalImageFiles.isNotEmpty) {
        final userId = AuthenticationRepository.instance.getUserID;
        final newImageUrls = await uploadPlaceImages(userId, placeId);
        allImageUrls.addAll(newImageUrls);
        await uploadPlaceImages(userId, placeId);
        allImageUrls.addAll(newImageUrls);
      }

      // Upload new videos
      List<String> allVideoUrls = [...existingVideoUrls];
      if (selectedVideoFiles.isNotEmpty) {
        final newVideoUrls = await uploadPlaceVideos(placeId);
        allVideoUrls.addAll(newVideoUrls);
      }

      // Prepare updated place - PRESERVE ALL EXISTING DATA
      final updatedPlace = PlaceModel(
        id: placeId,
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        address: selectedAddress.value,

        // Images
        thumbnail: allImageUrls.isNotEmpty
            ? allImageUrls.first
            : originalPlace.thumbnail,
        images: allImageUrls.length > 1
            ? allImageUrls.sublist(1)
            : originalPlace.images,

        // Category & Tags
        categoryId: selectedCategoryId.value,
        tags: selectedTags.toList(),

        // Contact info
        websiteUrl: websiteUrlController.text.trim().isEmpty
            ? originalPlace.websiteUrl
            : websiteUrlController.text.trim(),
        phoneNumber: phoneController.text.trim().isEmpty
            ? originalPlace.phoneNumber
            : phoneController.text.trim(),

        // ⚠️ CRITICAL: PRESERVE EXISTING DATA
        userId: originalPlace.userId,
        averageRating: originalPlace.averageRating,
        reviewsCount: originalPlace.reviewsCount,
        isFeatured: isFeatured.value,
        dateAdded: originalPlace.dateAdded ?? DateTime.now(),
        isFavorite: originalPlace.isFavorite,
        creatorName: UserController.instance.user.value.fullName,
        creatorAvatarUrl: UserController.instance.user.value.profilePicture,
        likeCount: originalPlace.likeCount,

        // ⚠️ MOST IMPORTANT: Preserve barcode or generate new
        barcodeData: originalPlace.barcodeData.isNotEmpty == true
            ? originalPlace.barcodeData
            : BarcodeService().generateBarcodeData(placeId),
        uniqueBarcode: originalPlace.uniqueBarcode?.isNotEmpty == true
            ? originalPlace.uniqueBarcode
            : 'QR_$placeId',

        // Preserve other important fields
        customQuestions: customQuestions.isNotEmpty
            ? customQuestions.toList()
            : originalPlace.customQuestions,
        ratingDistribution: originalPlace.ratingDistribution,
        videos: allVideoUrls,
      );

      // Update place in Firestore
      await placeRepository.updatePlace(updatedPlace);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: 'Updated place details',
        targetId: placeId,
        targetType: 'Place',
        metadata: {'title': updatedPlace.title},
      );

      // Update category link if changed
      if (originalPlace.categoryId != selectedCategoryId.value) {
        await _updateCategoryLinkSilently(
          placeId,
          originalPlace.categoryId,
          selectedCategoryId.value,
        );
      }

      // Update local lists
      updateLocalPlace(updatedPlace);

      // clearEditForm();
      update();
      Get.back();
      AppLoaders.successSnackBar(
        // title: 'Success!',
        title: txt.success,
        // message: 'Place "${updatedPlace.title}" has been updated!',
        message: txt.placeHasBeenUpdated,
        // message: txt.uploadingPhotosWithCount(place.images.length, placeId)
      );
    } catch (e) {
      // AppLoaders.errorSnackBar(title: 'Update Failed', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.updateFailed, message: e.toString());
    } finally {
      AppFullScreenLoader.stopLoading();
    }
  }

  /// Update category link silently
  Future<void> _updateCategoryLinkSilently(
    String placeId,
    String oldCategoryId,
    String newCategoryId,
  ) async {
    try {
      await placeRepository.updatePlaceCategory(
        placeId,
        oldCategoryId,
        newCategoryId,
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.ohSnap, message: e.toString());
    }
  }

  /// Update place in all local lists
  void updateLocalPlace(PlaceModel updatedPlace) {
    void updateInList(RxList<PlaceModel> list) {
      final index = list.indexWhere((p) => p.id == updatedPlace.id);
      if (index >= 0) {
        list[index] = updatedPlace;
      }
    }

    // Sync with main observable lists
    updateInList(featuredPlaces);
    updateInList(places);
    updateInList(categoryPlaces);
    updateInList(trendingPlaces);
    updateInList(newestPlaces);

    // Sync with paginated maps
    paginatedPlacesMap.forEach((categoryId, list) {
      final index = list.indexWhere((p) => p.id == updatedPlace.id);
      if (index >= 0) {
        list[index] = updatedPlace;
      }
    });

    // Sync with Search Results
    if (Get.isRegistered<AppSearchController>()) {
      // updateInList(AppSearchController.instance.searchResults);
      updateInList(AppSearchController.instance.placeResults);
    }

    // Refresh UI
    featuredPlaces.refresh();
    places.refresh();
    categoryPlaces.refresh();
    trendingPlaces.refresh();
    newestPlaces.refresh();
    update();
  }

  /// Delete place with confirmation
  Future<void> deletePlaceWithConfirmation(PlaceModel place) async {
    // ... existing implementation ...
    Get.defaultDialog(
      // title: 'Delete Place?',
      title: txt.deletePlace, // Use localized title
      middleText: txt.deletePlaceMessage(
        place.title,
      ), // Use localized message with parameter
      // middleText:
      //     'Are you sure you want to delete "${place.title}"? This action cannot be undone.',
      // middleText:
      //     'Are you sure you want to delete "${place.title}"? This action cannot be undone.',
      // textConfirm: 'Delete',
      textConfirm: txt.delete,
      // textCancel: 'Cancel',
      textCancel: txt.cancel,
      confirmTextColor: AppColors.white,
      onConfirm: () async {
        Navigator.of(Get.context!).pop();
        await deletePlace(place);
      },
      onCancel: () => Navigator.of(Get.context!).pop(),
    );
  }

  /// Actual delete implementation
  Future<void> deletePlace(PlaceModel place) async {
    try {
      AppFullScreenLoader.openLoadingDialog(
        // 'Deleting place...',
        txt.deletingPlace,
        AppImages.docerAnimation,
      );

      await placeRepository.deletePlace(place);

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.content,
        description: txt.logDeletedPlace,
        targetId: place.id,
        targetType: 'Place',
        metadata: {'title': place.title},
      );

      // Remove from local lists
      // manual removal ensures immediate UI update for robustness)
      featuredPlaces.removeWhere((p) => p.id == place.id);
      places.removeWhere((p) => p.id == place.id);
      categoryPlaces.removeWhere(
        (p) => p.id == place.id,
      ); // NEW: Remove from category list

      AppLoaders.successSnackBar(
        // title: 'Success!',
        title: txt.success,
        // message: 'Place "${place.title}" has been deleted',
        message: txt.placeHasBeenDeleted,
      );
      update();
    } catch (e) {
      // AppLoaders.errorSnackBar(title: 'Delete Failed', message: e.toString());
      AppLoaders.errorSnackBar(title: txt.deleteFailed, message: e.toString());
    } finally {
      AppFullScreenLoader.stopLoading();
    }
  }
}
