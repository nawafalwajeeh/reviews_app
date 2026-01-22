import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_storage/get_storage.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:reviews_app/features/review/controllers/category_controller.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/features/review/models/category_model.dart';
import 'package:reviews_app/features/review/models/category_extension.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/utils/constants/enums.dart';

// Search modes for smart behavior
enum SearchType {
  everything,
  places,
  categories,
  creators,
  posts,
  categoryOnly,
}

enum SearchMode { text, voice, category, suggestion }

class AppSearchController extends GetxController {
  static AppSearchController get instance => Get.find();

  /// GetStorage for persistence
  final _storage = GetStorage();
  static const String _historyKey = 'search_history';

  /// Results Variables
  final RxList<PlaceModel> placeResults = <PlaceModel>[].obs;
  final RxList<CategoryModel> categoryResults = <CategoryModel>[].obs;
  final RxList<UserModel> creatorResults = <UserModel>[].obs;
  final RxList<PostModel> postResults = <PostModel>[].obs;

  /// State Variables
  final RxBool isLoading = false.obs;
  final RxBool isListening = false.obs;
  final RxBool isRealTimeSearching = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString lastSearchQuery = ''.obs;
  final Rx<SearchType> currentSearchType = SearchType.everything.obs;
  final Rx<SearchMode> currentSearchMode = SearchMode.text.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxString selectedCategoryName = ''.obs;
  final RxBool showResults = false.obs;
  final RxBool hasSearched = false.obs;
  final RxBool isCategorySearch = false.obs;
  final RxInt selectedTab =
      0.obs; // 0: All, 1: Places, 2: Categories, 3: Creators, 4: Posts

  /// Smart Caching
  final RxList<PlaceModel> cachedPlaces = <PlaceModel>[].obs;
  final RxList<CategoryModel> cachedCategories = <CategoryModel>[].obs;
  final RxList<UserModel> cachedCreators = <UserModel>[].obs;
  final RxList<PostModel> cachedPosts = <PostModel>[].obs;

  /// Variables for category pagination
  final RxInt visibleCategoriesCount = 10.obs;
  final int categoriesPerPage = 10;

  DateTime? _lastCacheTime;
  static const _cacheValidityDuration = Duration(minutes: 3);

  /// Search History for Smart Suggestions
  final RxList<String> searchHistory = <String>[].obs;
  final RxMap<String, int> searchFrequency = <String, int>{}.obs;
  final RxList<String> trendingSearches = <String>[
    'Restaurants',
    'Hotels',
    'Coffee Shops',
    'Shopping Malls',
    'Parks',
    'Museums',
    'Beaches',
    'Cinemas',
  ].obs;

  /// Controllers
  final categoryController = CategoryController.instance;
  final placeController = PlaceController.instance;
  CreatorsController get creatorsController => CreatorsController.instance;
  PostController get postController => Get.isRegistered<PostController>()
      ? PostController.instance
      : Get.put(PostController());

  /// Speech to Text
  final stt.SpeechToText speechToText = stt.SpeechToText();
  final RxString recognizedText = ''.obs;
  final RxBool speechAvailable = false.obs;
  final RxString currentLanguage = 'en-US'.obs;
  Timer? _listenTimer;
  Timer? _debounceTimer;

  /// Language Options
  final Map<String, String> languageOptions = {
    'en-US': 'English',
    'ar-SA': 'العربية',
    'fr-FR': 'Français',
    'de-DE': 'Deutsch',
    'es-ES': 'Español',
    'it-IT': 'Italiano',
    'pt-PT': 'Português',
    'ru-RU': 'Русский',
    'ja-JP': '日本語',
    'ko-KR': '한국어',
  };

  /// Sorting & Filtering
  final List<String> sortingOptions = [
    'Relevance',
    'Highest Rated',
    'Most Reviewed',
    'Most Liked',
    'Newest',
    'Name (A-Z)',
    'Name (Z-A)',
  ];
  final RxString selectedSortingOption = 'Relevance'.obs;
  final RxDouble minRating = 0.0.obs;
  final RxBool showFeaturedOnly = false.obs;

  /// Layout Options
  final Rx<PlaceLayoutType> layoutType = PlaceLayoutType.list.obs;

  void toggleLayout() {
    switch (layoutType.value) {
      case PlaceLayoutType.list:
        layoutType.value = PlaceLayoutType.grid;
        break;
      case PlaceLayoutType.grid:
        layoutType.value = PlaceLayoutType.list;
        break;
      default:
        layoutType.value = PlaceLayoutType.list;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _initializeSpeechToText();
    _initializeCache();
    _loadSearchHistory();

    // Reactively update cache when other controllers load data
    ever(categoryController.allCategories, (_) => _cacheCategories());
    ever(creatorsController.allCreators, (_) => _cacheCreators());
    ever(postController.allPosts, (_) => _cachePosts());

    // Set up debounce for real-time hybrid search
    debounce(searchQuery, (String query) {
      if (query.isNotEmpty) {
        _performHybridSearch(query);
      } else {
        clearSearch();
      }
    }, time: const Duration(milliseconds: 350));
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    _listenTimer?.cancel();
    super.onClose();
  }

  /// ========== INITIALIZATION ==========
  Future<void> _initializeSpeechToText() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted) {
        speechAvailable.value = await speechToText.initialize(
          onStatus: (status) => isListening.value = status != 'notListening',
          onError: (_) => isListening.value = false,
        );
      }
    } catch (e) {
      speechAvailable.value = false;
      print('Speech initialization error: $e');
    }
  }

  Future<void> _initializeCache() async {
    try {
      // 1. Load Categories and Creators IMMEDIATELY (Fastest)
      // These are usually already available in their respective controllers
      await Future.wait([_cacheCategories(), _cacheCreators(), _cachePosts()]);

      // 2. Load Places in the background (Slowest - 800+ items)
      // We don't await this here to prevent blocking the UI layout
      _cachePlaces().then((_) {
        _lastCacheTime = DateTime.now();
      });

      print('✅ Essential cache initialized successfully');
    } catch (e) {
      print('❌ Cache initialization error: $e');
    }
  }

  /// ========== CACHING METHODS ==========
  Future<void> _cachePlaces() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .limit(800)
          .get();

      cachedPlaces.assignAll(
        snapshot.docs.map((doc) {
          return PlaceModel.fromSnapshot(
            doc as DocumentSnapshot<Map<String, dynamic>>,
          );
        }).toList(),
      );
      print('✅ Cached ${cachedPlaces.length} places');
    } catch (e) {
      cachedPlaces.clear();
      print('❌ Place cache error: $e');
    }
  }

  Future<void> _cacheCategories() async {
    try {
      cachedCategories.assignAll(categoryController.allCategories);
      print('✅ Cached ${cachedCategories.length} categories');
    } catch (e) {
      cachedCategories.clear();
      print('❌ Category cache error: $e');
    }
  }

  Future<void> _cacheCreators() async {
    try {
      cachedCreators.assignAll(creatorsController.allCreators);
      print('✅ Cached ${cachedCreators.length} creators');
    } catch (e) {
      cachedCreators.clear();
      print('❌ Creator cache error: $e');
    }
  }

  Future<void> _cachePosts() async {
    try {
      cachedPosts.assignAll(postController.allPosts);
      print('✅ Cached ${cachedPosts.length} posts');
    } catch (e) {
      cachedPosts.clear();
      print('❌ Post cache error: $e');
    }
  }

  Future<void> _ensureFreshCache() async {
    if (_lastCacheTime == null ||
        DateTime.now().difference(_lastCacheTime!) > _cacheValidityDuration) {
      await _initializeCache();
    }
  }

  /// ========== SMART SEARCH METHODS ==========

  /// **1. Main Method: Handles ALL types of searches**
  Future<void> smartSearch({
    required String query,
    SearchType searchType = SearchType.everything,
    SearchMode searchMode = SearchMode.text,
    String? categoryId,
    String? categoryName,
    bool isCategoryTap = false,
  }) async {
    if (query.isEmpty && categoryId == null) {
      clearSearch();
      return;
    }

    // Update state
    searchQuery.value = query;
    currentSearchType.value = searchType;
    currentSearchMode.value = searchMode;
    isLoading.value = true;
    hasSearched.value = true;
    isCategorySearch.value = isCategoryTap;

    if (categoryId != null) {
      selectedCategoryId.value = categoryId;
    }
    if (categoryName != null) {
      selectedCategoryName.value = categoryName;
    }

    try {
      await _ensureFreshCache();
      clearAllResults();

      // Add to search history for non-category searches
      if (!isCategoryTap && query.isNotEmpty) {
        _addToSearchHistory(query);
      }

      // Perform search based on type
      switch (searchType) {
        case SearchType.everything:
          await _searchEverything(query);
          // Trigger background fetch for freshness
          _backgroundServerFetch(query);
          break;
        case SearchType.places:
          await _searchPlaces(query, categoryId: categoryId);
          break;
        case SearchType.categories:
          await _searchCategories(query);
          break;
        case SearchType.creators:
          await _searchCreators(query);
          break;
        case SearchType.posts:
          await _searchPosts(query);
          break;
        case SearchType.categoryOnly:
          await _searchCategoryOnly(categoryId: categoryId);
          break;
      }

      // Apply filters if this is a places search
      if (searchType == SearchType.everything ||
          searchType == SearchType.places ||
          searchType == SearchType.categoryOnly) {
        _applyFilters();
      }

      // Apply sorting
      _applySmartSorting();

      showResults.value = true;
    } catch (e) {
      print('❌ Search error: $e');
      AppLoaders.errorSnackBar(title: 'Search Error', message: e.toString());
      clearAllResults();
    } finally {
      isLoading.value = false;
    }
  }

  /// **2. Real-time Search as User Types**
  void onSearchQueryChanged(String query) {
    searchQuery.value = query;

    _debounceTimer?.cancel();

    if (query.isEmpty) {
      showResults.value = false;
      hasSearched.value = false;
      clearAllResults();
      return;
    }

    isRealTimeSearching.value = true;
    hasSearched.value = true;
    currentSearchMode.value = SearchMode.text;
    currentSearchType.value = selectedCategoryId.value.isNotEmpty
        ? SearchType.categoryOnly
        : SearchType.everything;

    // Don't force reset category search if we are refining within a category
    if (selectedCategoryId.value.isEmpty) {
      isCategorySearch.value = false;
    }

    // Smart debounce: shorter for short queries, longer for longer ones
    final debounceTime = query.length < 3
        ? Duration(milliseconds: 300)
        : Duration(milliseconds: 500);

    _debounceTimer = Timer(debounceTime, () {
      _performRealTimeSearch(query);
    });
  }

  /// ========== HYBRID SEARCH ENGINE ==========

  /// Helper to match query against text using "AND" logic for multiple words
  /// ENHANCED: Supports Arabic normalization (interchangeable characters like ه/ة, ا/أ/إ, ي/ى)
  bool _matchesQuery(String source, String query) {
    if (query.isEmpty) return true;

    // Normalize both source and query for robust Arabic matching
    final normalizedSource = _normalizeArabic(source.toLowerCase());
    final normalizedQuery = _normalizeArabic(query.toLowerCase());

    final queryWords = normalizedQuery.split(' ').where((w) => w.isNotEmpty);

    // All query words must be present in the source
    return queryWords.every((word) => normalizedSource.contains(word));
  }

  /// Normalizes Arabic characters to treat variations as the same character
  String _normalizeArabic(String text) {
    return text
        .replaceAll('ة', 'ه')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي');
  }

  Future<void> _performHybridSearch(String query) async {
    if (query.isEmpty) {
      isRealTimeSearching.value = false;
      return;
    }

    try {
      isRealTimeSearching.value = true;
      hasSearched.value = true;

      // Step 1: Instant Local Search (Performance Priority)
      await _ensureFreshCache();

      // Local filtering with multi-word logic
      final List<PlaceModel> localPlaces = cachedPlaces
          .where(
            (p) => _matchesQuery(
              "${p.id} ${p.title} ${p.description} ${(p.tags ?? []).join(' ')} ${p.address.toString()} ${p.phoneNumber ?? ''} ${p.websiteUrl ?? ''}",
              query,
            ),
          )
          .toList();

      // CATEGORY MATCHING (Raw + Localized)
      final context = Get.context;
      final List<CategoryModel> localCategories = cachedCategories.where((c) {
        final rawMatch = _matchesQuery("${c.id} ${c.name}", query);
        bool localizedMatch = false;
        if (context != null) {
          localizedMatch = _matchesQuery(c.getLocalizedName(context), query);
        }
        return rawMatch || localizedMatch;
      }).toList();

      // PRIORITIZE CATEGORIES: Boost exact category matches
      localCategories.sort((a, b) {
        final queryLower = query.toLowerCase().trim();
        final aName = a.name.toLowerCase();
        final bName = b.name.toLowerCase();
        if (aName == queryLower) return -1;
        if (bName == queryLower) return 1;
        return 0;
      });

      final List<UserModel> localCreators = cachedCreators
          .where(
            (u) => _matchesQuery(
              "${u.id} ${u.fullName} ${u.userName} ${u.bio}",
              query,
            ),
          )
          .toList();

      final List<PostModel> localPosts = cachedPosts
          .where((p) => _matchesQuery("${p.id} ${p.title} ${p.content}", query))
          .toList();

      // Update UI Instantly with local results
      placeResults.assignAll(localPlaces.take(20));
      categoryResults.assignAll(localCategories.take(15));
      creatorResults.assignAll(localCreators.take(15));
      postResults.assignAll(localPosts.take(20));

      showResults.value = true;

      // Step 2: Background Server Fetch (Freshness Priority)
      _backgroundServerFetch(query);
    } catch (e) {
      print('Hybrid search error: $e');
    } finally {
      isRealTimeSearching.value = false;
    }
  }

  Future<void> _backgroundServerFetch(String query) async {
    final queryTrimmed = query.trim();
    if (queryTrimmed.length < 3) {
      return; // Only fetch for 3+ chars to save quota
    }

    // Anti-flicker delay
    await Future.delayed(const Duration(milliseconds: 400));
    if (searchQuery.value != query) return;

    try {
      // 1. Fetch Fresh Places from Firestore (Omni-Field logic)
      final List<PlaceModel> serverPlaces = [];

      // Query A: By Title
      final titleSnapshot = await FirebaseFirestore.instance
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('Title', isGreaterThanOrEqualTo: queryTrimmed)
          .where('Title', isLessThanOrEqualTo: '$queryTrimmed\uf8ff')
          .limit(15)
          .get();
      serverPlaces.addAll(
        titleSnapshot.docs.map(
          (doc) => PlaceModel.fromSnapshot(
            doc as DocumentSnapshot<Map<String, dynamic>>,
          ),
        ),
      );

      // Query B: By Tags (Robust match)
      final tagsSnapshot = await FirebaseFirestore.instance
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('Tags', arrayContains: queryTrimmed)
          .limit(10)
          .get();
      serverPlaces.addAll(
        tagsSnapshot.docs.map(
          (doc) => PlaceModel.fromSnapshot(
            doc as DocumentSnapshot<Map<String, dynamic>>,
          ),
        ),
      );

      // Query C: Direct ID Lookup
      if (queryTrimmed.length >= 10) {
        final directPlaceDoc = await FirebaseFirestore.instance
            .collection('Places')
            .doc(queryTrimmed)
            .get();
        if (directPlaceDoc.exists) {
          serverPlaces.add(PlaceModel.fromSnapshot(directPlaceDoc));
        }
      }

      // 2. Fetch Fresh Creators (Omni-Field logic)
      final List<UserModel> serverCreators = [];

      // Query A: By FirstName
      final nameSnapshot = await FirebaseFirestore.instance
          .collection('Users')
          .where('FirstName', isGreaterThanOrEqualTo: queryTrimmed)
          .where('FirstName', isLessThanOrEqualTo: '$queryTrimmed\uf8ff')
          .limit(10)
          .get();
      serverCreators.addAll(
        nameSnapshot.docs.map((doc) => UserModel.fromSnapshot(doc)),
      );

      // Query B: By Username (Robust match)
      final userSnapshot = await FirebaseFirestore.instance
          .collection('Users')
          .where('Username', isGreaterThanOrEqualTo: queryTrimmed)
          .where('Username', isLessThanOrEqualTo: '$queryTrimmed\uf8ff')
          .limit(10)
          .get();
      serverCreators.addAll(
        userSnapshot.docs.map((doc) => UserModel.fromSnapshot(doc)),
      );

      // Query C: Direct ID Lookup
      if (queryTrimmed.length >= 10) {
        final directUserDoc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(queryTrimmed)
            .get();
        if (directUserDoc.exists) {
          serverCreators.add(UserModel.fromSnapshot(directUserDoc));
        }
      }

      // 3. Fetch Fresh Posts (Omni-Field logic)
      final List<PostModel> serverPosts = [];

      // Query A: By Title
      final postSnapshot = await FirebaseFirestore.instance
          .collection('Posts')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('title', isGreaterThanOrEqualTo: queryTrimmed)
          .where('title', isLessThanOrEqualTo: '$queryTrimmed\uf8ff')
          .limit(10)
          .get();
      serverPosts.addAll(
        postSnapshot.docs.map((doc) => PostModel.fromSnapshot(doc)),
      );

      // Query B: Direct ID Lookup
      if (queryTrimmed.length >= 10) {
        final directPostDoc = await FirebaseFirestore.instance
            .collection('Posts')
            .doc(queryTrimmed)
            .get();
        if (directPostDoc.exists) {
          serverPosts.add(PostModel.fromSnapshot(directPostDoc));
        }
      }

      // 4. Fetch Fresh Categories
      final List<CategoryModel> serverCategories = [];

      // Query A: By Name
      final catSnapshot = await FirebaseFirestore.instance
          .collection('Categories')
          .where('Name', isGreaterThanOrEqualTo: queryTrimmed)
          .where('Name', isLessThanOrEqualTo: '$queryTrimmed\uf8ff')
          .limit(10)
          .get();
      serverCategories.addAll(
        catSnapshot.docs.map((doc) => CategoryModel.fromSnapshot(doc)),
      );

      // Query B: Direct ID Lookup
      if (queryTrimmed.length >= 10) {
        final directCatDoc = await FirebaseFirestore.instance
            .collection('Categories')
            .doc(queryTrimmed)
            .get();
        if (directCatDoc.exists) {
          serverCategories.add(CategoryModel.fromSnapshot(directCatDoc));
        }
      }

      // 5. Merge Results (Ensure uniqueness by ID)

      // Merge Places
      for (var p in serverPlaces) {
        if (!placeResults.any((existing) => existing.id == p.id)) {
          placeResults.add(p);
        }
      }

      // Merge Creators
      for (var c in serverCreators) {
        if (!creatorResults.any((existing) => existing.id == c.id)) {
          creatorResults.add(c);
        }
      }

      // Merge Posts
      for (var pt in serverPosts) {
        if (!postResults.any((existing) => existing.id == pt.id)) {
          postResults.add(pt);
        }
      }

      // Merge Categories
      for (var cat in serverCategories) {
        if (!categoryResults.any((existing) => existing.id == cat.id)) {
          categoryResults.add(cat);
        }
      }

      // Sort by relevance/priority
      _applySmartSorting();
    } catch (e) {
      print('Background fetch error: $e');
    }
  }

  Future<void> _backgroundServerFetchByCategory(String categoryId) async {
    try {
      // 1. Fetch places for this category (Fresh from Server)
      final placeSnapshot = await FirebaseFirestore.instance
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('CategoryId', isEqualTo: categoryId)
          .limit(30)
          .get();

      final serverPlaces = placeSnapshot.docs
          .map(
            (doc) => PlaceModel.fromSnapshot(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList();

      // 2. ALSO Fetch Posts that might be categorized here (Robustness)
      final postSnapshot = await FirebaseFirestore.instance
          .collection('Posts')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('categories', arrayContains: categoryId)
          .limit(15)
          .get();

      final serverPosts = postSnapshot.docs
          .map((doc) => PostModel.fromSnapshot(doc))
          .toList();

      // 3. Merge Results (Ensure uniqueness)
      for (var p in serverPlaces) {
        if (!placeResults.any((existing) => existing.id == p.id)) {
          placeResults.add(p);
        }
      }
      for (var pt in serverPosts) {
        if (!postResults.any((existing) => existing.id == pt.id)) {
          postResults.add(pt);
        }
      }

      _applySmartSorting();
    } catch (e) {
      print('Background category fetch error: $e');
    }
  }

  Future<void> _performRealTimeSearch(String query) async {
    await _performHybridSearch(query);
  }

  Future<void> _searchEverything(String query) async {
    final context = Get.context;

    // Search all entities with multi-word matching & Omni-field support
    placeResults.assignAll(
      cachedPlaces
          .where(
            (p) => _matchesQuery(
              "${p.id} ${p.title} ${p.description} ${(p.tags ?? []).join(' ')} ${p.address.toString()} ${p.phoneNumber ?? ''} ${p.websiteUrl ?? ''}",
              query,
            ),
          )
          .toList(),
    );

    categoryResults.assignAll(
      cachedCategories.where((c) {
        final rawMatch = _matchesQuery("${c.id} ${c.name}", query);
        bool localizedMatch = false;
        if (context != null) {
          localizedMatch = _matchesQuery(c.getLocalizedName(context), query);
        }
        return rawMatch || localizedMatch;
      }).toList(),
    );

    creatorResults.assignAll(
      cachedCreators
          .where(
            (u) => _matchesQuery(
              "${u.id} ${u.fullName} ${u.userName} ${u.bio}",
              query,
            ),
          )
          .toList(),
    );

    postResults.assignAll(
      cachedPosts
          .where((p) => _matchesQuery("${p.id} ${p.title} ${p.content}", query))
          .toList(),
    );
  }

  /// **4. Search Places Only**
  Future<void> _searchPlaces(String query, {String? categoryId}) async {
    final queryLower = query.toLowerCase();

    List<PlaceModel> results;

    if (categoryId != null && categoryId.isNotEmpty) {
      results = cachedPlaces
          .where(
            (place) =>
                place.categoryId == categoryId &&
                (place.title.toLowerCase().contains(queryLower) ||
                    place.description.toLowerCase().contains(queryLower)),
          )
          .toList();
    } else {
      results = cachedPlaces
          .where(
            (place) =>
                place.title.toLowerCase().contains(queryLower) ||
                place.description.toLowerCase().contains(queryLower) ||
                (place.tags ?? []).any(
                  (tag) => tag.toLowerCase().contains(queryLower),
                ),
          )
          .toList();
    }

    placeResults.assignAll(results);
  }

  /// **5. Search Categories Only**
  Future<void> _searchCategories(String query) async {
    final queryLower = query.toLowerCase();
    categoryResults.assignAll(
      cachedCategories
          .where((category) => category.name.toLowerCase().contains(queryLower))
          .toList(),
    );
  }

  /// **6. Search Category ONLY (when category is tapped) - SHOWS ALL PLACES IN CATEGORY**
  Future<void> _searchCategoryOnly({required String? categoryId}) async {
    if (categoryId == null || categoryId.isEmpty) return;

    // 1. Local Cache Match
    final results = cachedPlaces
        .where((place) => place.categoryId == categoryId)
        .toList();
    placeResults.assignAll(results);

    // 2. Clear unrelated results but keep the door open for query matches in hybrid search
    categoryResults.clear();

    // 3. Trigger server fetch specifically for this category to get MORE than just local cache
    _backgroundServerFetchByCategory(categoryId);

    // 4. Also search for creators and posts that might be relevant to this category name
    if (selectedCategoryName.value.isNotEmpty) {
      final catName = selectedCategoryName.value;
      creatorResults.assignAll(
        cachedCreators
            .where((u) => _matchesQuery("${u.fullName} ${u.userName}", catName))
            .toList(),
      );
      postResults.assignAll(
        cachedPosts
            .where((p) => _matchesQuery("${p.title} ${p.content}", catName))
            .toList(),
      );
    }
  }

  /// **7. Search Creators Only**
  Future<void> _searchCreators(String query) async {
    creatorResults.assignAll(
      cachedCreators
          .where((u) => _matchesQuery("${u.fullName} ${u.userName}", query))
          .toList(),
    );
  }

  /// **8. Search Posts Only**
  Future<void> _searchPosts(String query) async {
    postResults.assignAll(
      cachedPosts
          .where((p) => _matchesQuery("${p.title} ${p.content}", query))
          .toList(),
    );
  }

  /// ========== VOICE SEARCH ==========
  void startListening() async {
    try {
      // Clear previous text
      recognizedText.value = '';

      // Initialize if not ready
      if (!speechAvailable.value) {
        await _initializeSpeechToText();
      }

      if (speechAvailable.value) {
        isListening.value = true;
        currentSearchMode.value = SearchMode.voice;
        isCategorySearch.value = false;

        _listenTimer?.cancel();
        _listenTimer = Timer(const Duration(seconds: 15), stopListening);

        await speechToText.listen(
          onResult: (result) {
            recognizedText.value = result.recognizedWords;
            if (result.finalResult) {
              searchQuery.value = result.recognizedWords;
              // Stop listening and trigger search
              stopListening();
              smartSearch(
                query: result.recognizedWords,
                searchType: SearchType.everything,
                searchMode: SearchMode.voice,
              );
            }
          },
          localeId: currentLanguage.value,
          cancelOnError: true,
          listenMode: stt.ListenMode.search,
        );
      } else {
        isListening.value = false;
        final context = Get.context;
        if (context != null) {
          final locale = AppLocalizations.of(context);
          AppLoaders.warningSnackBar(
            title: locale.voiceSearchUnavailable,
            message: locale.voiceSearchUnavailable,
          );
        }
      }
    } catch (e) {
      isListening.value = false;
      print('Start listening error: $e');
    }
  }

  void stopListening() async {
    try {
      _listenTimer?.cancel();
      await speechToText.stop();
      isListening.value = false;
    } catch (e) {
      print('Stop listening error: $e');
    }
  }

  /// ========== CATEGORY SEARCH ==========
  Future<void> searchByCategory({
    required String categoryId,
    required String categoryName,
    required BuildContext context,
  }) async {
    // Set search query to category name
    searchQuery.value = categoryName;
    selectedCategoryId.value = categoryId;
    selectedCategoryName.value = categoryName;
    isCategorySearch.value = true;

    // Perform category-only search (shows ALL places in category)
    await smartSearch(
      query: categoryName,
      searchType: SearchType.categoryOnly,
      searchMode: SearchMode.category,
      categoryId: categoryId,
      categoryName: categoryName,
      isCategoryTap: true,
    );
  }

  /// Search by category name (used by snippet)
  Future<void> searchByCategoryName(String name, BuildContext context) async {
    final category = cachedCategories.firstWhere((cat) {
      final normName = _normalizeArabic(name.toLowerCase());
      final rawMatch = _normalizeArabic(cat.name.toLowerCase()) == normName;
      final localizedMatch =
          _normalizeArabic(cat.getLocalizedName(context).toLowerCase()) ==
          normName;
      return rawMatch || localizedMatch;
    }, orElse: () => CategoryModel.empty());

    if (category.id.isNotEmpty) {
      await searchByCategory(
        categoryId: category.id,
        categoryName: name,
        context: context,
      );
    } else {
      // Fallback to normal search if category not found
      await smartSearch(query: name, searchType: SearchType.everything);
    }
  }

  /// ========== CLEAR METHODS ==========
  /// Clear only category search (keeps text if any)
  void clearCategorySearch() {
    if (selectedCategoryId.value.isNotEmpty) {
      selectedCategoryId.value = '';
      selectedCategoryName.value = '';
      isCategorySearch.value = false;
      // Don't clear searchQuery here - let user keep typing
      clearAllResults();
      resetCategories();
    }
  }

  /// Clear all search completely
  void clearSearch() {
    searchQuery.value = '';
    recognizedText.value = '';
    selectedCategoryId.value = '';
    selectedCategoryName.value = '';
    isCategorySearch.value = false;
    minRating.value = 0.0;
    showFeaturedOnly.value = false;
    currentSearchType.value = SearchType.everything;
    currentSearchMode.value = SearchMode.text;
    showResults.value = false;
    hasSearched.value = false;
    clearAllResults();
    resetCategories();
  }

  void clearAllResults() {
    placeResults.clear();
    categoryResults.clear();
    creatorResults.clear();
    postResults.clear();
  }

  /// ========== FILTERS & SORTING ==========
  void _applyFilters() {
    if (minRating.value > 0) {
      placeResults.assignAll(
        placeResults
            .where((place) => place.averageRating >= minRating.value)
            .toList(),
      );
    }

    if (showFeaturedOnly.value) {
      placeResults.assignAll(
        placeResults.where((place) => place.isFeatured == true).toList(),
      );
    }
  }

  void _applySmartSorting() {
    switch (selectedSortingOption.value) {
      case 'Highest Rated':
        placeResults.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case 'Most Reviewed':
        placeResults.sort((a, b) => b.reviewsCount.compareTo(a.reviewsCount));
        break;
      case 'Most Liked':
        placeResults.sort((a, b) => b.likeCount.compareTo(a.likeCount));
        break;
      case 'Newest':
        placeResults.sort((a, b) {
          final aDate = a.dateAdded ?? DateTime(2000);
          final bDate = b.dateAdded ?? DateTime(2000);
          return bDate.compareTo(aDate);
        });
        break;
      case 'Name (A-Z)':
        placeResults.sort((a, b) => a.title.compareTo(b.title));
        categoryResults.sort((a, b) => a.name.compareTo(b.name));
        creatorResults.sort((a, b) => a.fullName.compareTo(b.fullName));
        postResults.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Name (Z-A)':
        placeResults.sort((a, b) => b.title.compareTo(a.title));
        categoryResults.sort((a, b) => b.name.compareTo(a.name));
        creatorResults.sort((a, b) => b.fullName.compareTo(a.fullName));
        postResults.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'Relevance':
      default:
        // Keep original order (relevance from search)
        break;
    }
  }

  void applyFiltersAndSearch() {
    if (searchQuery.value.isNotEmpty || selectedCategoryId.value.isNotEmpty) {
      smartSearch(
        query: searchQuery.value,
        searchType: selectedCategoryId.value.isNotEmpty
            ? SearchType.categoryOnly
            : currentSearchType.value,
        categoryId: selectedCategoryId.value.isEmpty
            ? null
            : selectedCategoryId.value,
      );
    }
  }

  /// ========== SEARCH HISTORY ==========
  /// ========== PERSISTENCE ==========
  void _loadSearchHistory() {
    try {
      final List<dynamic>? history = _storage.read<List<dynamic>>(_historyKey);
      if (history != null) {
        searchHistory.assignAll(history.cast<String>());
        print('✅ Loaded ${searchHistory.length} items from search history');
      }
    } catch (e) {
      print('❌ Error loading search history: $e');
    }
  }

  void _saveSearchHistory() {
    try {
      _storage.write(_historyKey, searchHistory.toList());
    } catch (e) {
      print('❌ Error saving search history: $e');
    }
  }

  void _addToSearchHistory(String query) {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return;

    // Update history list
    if (searchHistory.contains(trimmedQuery)) {
      searchHistory.remove(trimmedQuery);
    }
    searchHistory.insert(0, trimmedQuery);

    // Keep only last 15 searches
    if (searchHistory.length > 15) {
      searchHistory.removeLast();
    }

    _saveSearchHistory();
  }

  List getSmartSuggestions(String query) {
    if (query.isEmpty) {
      // Show trending + recent searches when empty
      return <dynamic>{
        ...trendingSearches.take(5),
        ...searchHistory.take(5),
      }.toList();
    }

    final queryNorm = _normalizeArabic(query.toLowerCase());
    final suggestions = <String>[];

    // 1. Search history matches
    for (final history in searchHistory) {
      if (_normalizeArabic(history.toLowerCase()).contains(queryNorm)) {
        suggestions.add(history);
      }
    }

    // 2. Trending matches
    for (final trending in trendingSearches) {
      if (_normalizeArabic(trending.toLowerCase()).contains(queryNorm)) {
        suggestions.add(trending);
      }
    }

    // 3. Category matches
    for (final category in cachedCategories) {
      if (_normalizeArabic(category.name.toLowerCase()).contains(queryNorm)) {
        suggestions.add(category.name);
      }
    }

    // Remove duplicates and limit
    return suggestions.toSet().take(10).toList();
  }

  /// ========== UTILITIES ==========
  int get totalResultsCount {
    return placeResults.length +
        categoryResults.length +
        creatorResults.length +
        postResults.length;
  }

  bool get hasResults {
    return placeResults.isNotEmpty ||
        categoryResults.isNotEmpty ||
        creatorResults.isNotEmpty ||
        postResults.isNotEmpty;
  }

  /// Get visible categories for pagination (returns English names for the snippet logic)
  List<String> getVisibleCategories() {
    try {
      return cachedCategories
          .where((cat) => cat.name.isNotEmpty)
          .take(visibleCategoriesCount.value)
          .map((cat) => cat.name)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Check if there are more categories
  bool get hasMoreCategories {
    return visibleCategoriesCount.value < cachedCategories.length;
  }

  /// Load more categories
  void loadMoreCategories() {
    if (visibleCategoriesCount.value < cachedCategories.length) {
      visibleCategoriesCount.value += categoriesPerPage;
    }
  }

  /// Reset categories to initial count
  void resetCategories() {
    visibleCategoriesCount.value = categoriesPerPage;
  }

  /// Show all categories
  void showAllCategories() {
    visibleCategoriesCount.value = cachedCategories.length;
  }

  /// Get search suggestions (for categories)
  List<String> getSearchSuggestions() {
    try {
      // Get category names for suggestions
      return cachedCategories
          .where((cat) => cat.name.isNotEmpty)
          .map((cat) => cat.name)
          .toList();
    } catch (e) {
      return [];
    }
  }

  CategoryModel? getCategoryById(String categoryId) {
    try {
      return cachedCategories.firstWhere(
        (cat) => cat.id == categoryId,
        orElse: () => CategoryModel.empty(),
      );
    } catch (e) {
      return null;
    }
  }

  Future<List<PlaceModel>> getTrendingPlaces() async {
    try {
      if (placeController.featuredPlaces.isNotEmpty) {
        return placeController.featuredPlaces.take(8).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  void toggleLanguage() {
    final languages = languageOptions.keys.toList();
    final currentIndex = languages.indexOf(currentLanguage.value);
    final nextIndex = (currentIndex + 1) % languages.length;
    currentLanguage.value = languages[nextIndex];
  }

  String get currentLanguageName {
    return languageOptions[currentLanguage.value] ?? 'English';
  }

  void invalidateCache() {
    cachedPlaces.clear();
    cachedCategories.clear();
    cachedCreators.clear();
    cachedPosts.clear();
    _lastCacheTime = null;
  }

  /// Quick methods for UI convenience
  Future<void> searchEverything(String query) =>
      smartSearch(query: query, searchType: SearchType.everything);

  Future<void> searchOnlyPlaces(String query) =>
      smartSearch(query: query, searchType: SearchType.places);
}
