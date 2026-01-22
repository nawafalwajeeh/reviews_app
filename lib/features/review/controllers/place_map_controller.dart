import 'dart:async';
import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:reviews_app/features/review/models/search_suggestion.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:uuid/uuid.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/features/review/controllers/category_controller.dart';
import '../../../data/services/map_service/map_service.dart';
import '../../../data/repositories/place/place_repository.dart'; // Add this import
import '../../../utils/constants/enums.dart';
import '../../../utils/constants/marker_icons.dart';
import '../../../utils/constants/map_styles.dart';
import '../../../utils/logging/logger.dart';
import '../../personalization/controllers/user_controller.dart';
import '../../personalization/models/address_model.dart';
import '../models/category_model.dart';
import '../models/google_search_suggestions.dart';
import '../models/recent_search.dart';
import '../models/directions_model.dart';
import '../models/search_filter_model.dart';
import '../../../data/services/map_service/directions_service/directions_service.dart';

class PlacesMapController extends GetxController {
  static PlacesMapController get instance => Get.find();

  // --- CORE MAP VARIABLES ---
  final currentLocation = Rx<LocationData?>(null);
  final pickedLocation = Rx<LatLng?>(null);
  final locationName = 'Getting location...'.obs;
  final markers = <Marker>{}.obs;
  final polylines = <Polyline>{}.obs;
  final isLoading = false.obs;

  // --- DIRECTIONS & ROUTING ---
  final Rx<DirectionsModel?> currentDirections = Rx<DirectionsModel?>(null);
  final showDirections = false.obs;
  final isLoadingDirections = false.obs;
  final selectedRouteIndex = 0.obs;

  // --- PLACES INTEGRATION ---
  final RxList<PlaceModel> displayedPlaces = <PlaceModel>[].obs;
  final Rx<PlaceModel?> selectedPlace = Rx<PlaceModel?>(null);
  PlaceModel? initialPlace; // Place to highlight when map opens
  final RxString selectedCategoryId = ''.obs;
  final RxList<PlaceModel> nearbyPlaces = <PlaceModel>[].obs;
  final RxDouble searchRadius = 5000.0.obs; // 5km default

  // --- ENHANCED SEARCH & UI ---
  final TextEditingController searchController = TextEditingController();
  final searchQuery = ''.obs;
  final searchSuggestions = <SearchSuggestion>[].obs;
  final recentSearches = <RecentSearch>[].obs;
  final isSearching = false.obs;
  final showLocationDetails = false.obs;
  final showBottomSheet = false.obs;

  // --- MAP STYLING & TYPE ---
  final currentMapType = MapType.normal.obs;
  final enabledMapDetails = <MapDetail>[].obs;
  final isDarkMode =
      false.obs; // Map Styles (Reactive for direct widget binding)
  final RxnString currentMapStyle = RxnString();

  // --- PREMIUM FEATURES ---
  final Rx<LatLng?> currentMapCenter = Rx<LatLng?>(null);
  final RxString currentLocationName = ''.obs; // City/Area name
  final RxDouble distanceToSelectedPlace = 0.0.obs;
  final RxDouble currentZoomLevel = 15.0.obs;
  final RxInt totalPlacesCount = 0.obs;
  final RxDouble currentBearing = 0.0.obs;
  final RxBool is3DEnabled = false.obs;

  // --- SEARCH FILTERS ---
  final Rx<SearchFilterModel> searchFilters = Rx<SearchFilterModel>(
    SearchFilterModel.empty(),
  );
  final RxList<PlaceModel> filteredPlaces = <PlaceModel>[].obs;

  // --- VOICE SEARCH ---
  final stt.SpeechToText speech = stt.SpeechToText();
  final isListening = false.obs;
  final speechText = ''.obs;

  // --- TECHNICAL ---
  StreamSubscription<LocationData>? _locationSubscription;
  final mapControllerCompleter = Completer<GoogleMapController>();
  GoogleMapController? googleMapController;
  Timer? _searchDebounceTimer;
  Timer? _mapMoveDebounceTimer;
  bool _isInitialMapSetupComplete = false;

  // --- GETX CONTROLLERS ---
  final PlaceController placeController = Get.find();
  final CategoryController categoryController = Get.find();

  @override
  void onInit() {
    super.onInit();
    // Initialize map style based on current theme BEFORE map is created
    // _initializeMapStyle();
    _initializeApp();

    // Listen to changes in places from the main controller
    // ever(placeController.places, (_) {
    //   _loadPlaces(); // Removed: Map now manages its own full list independent of Home feed
    // });
    // ever(Get.isPlatformDarkMode.obs, (_) => updateMapStyle(Get.isDarkMode));
    // ever(isDarkMode.value, (_) => applyCurrentMapStyle());
  }

  Future<void> _initializeApp() async {
    isLoading.value = true;

    try {
      await _initializeSpeech();

      getCurrentLocation();
      _loadRecentSearches();
      _loadPlaces();

      // Try to get cached location immediately for instant UI feedback
      final location = Location();
      try {
        final cachedLocation = await location.getLocation();
        if (cachedLocation.latitude != null) {
          currentLocation.value = cachedLocation;
          pickedLocation.value = LatLng(
            cachedLocation.latitude!,
            cachedLocation.longitude!,
          );
        }
      } catch (_) {
        // Ignore cache errors, will do full fetch next
        AppLoggerHelper.warning('Could not get cached location immediately');
      }

      // getCurrentLocation();
      // _loadRecentSearches();
      _loadPlaces();

      // Update unique locations for country/city filters
      _updateUniqueLocations();

      fetchTotalPlacesCount();
    } catch (e) {
      AppLoggerHelper.error('App initialization error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _initializeSpeech() async {
    try {
      await speech.initialize();
    } catch (e) {
      AppLoggerHelper.error('Speech initialization error: $e');
    }
  }

  // Add this helper method
  void _forceStopLoading() {
    // Stop loading after max 5 seconds no matter what
    Future.delayed(const Duration(seconds: 5), () {
      if (isLoading.value) {
        AppLoggerHelper.warning('Forced loading stop after timeout');
        isLoading.value = false;
      }
    });
  }

  // --- PLACES INTEGRATION METHODS ---
  Future<void> _loadPlaces() async {
    try {
      AppLoggerHelper.info('Loading full place list for Map...');

      // Start timeout timer
      _forceStopLoading();

      // Fetch ALL places from repository (limit 1000) instead of using local controller subset
      final placeRepository = Get.put(PlaceRepository());
      final allMapPlaces = await placeRepository.fetchAllPlacesForMap();

      AppLoggerHelper.info(
        'Total places loaded for Map: ${allMapPlaces.length} (Limit 1000)',
      );

      displayedPlaces.assignAll(allMapPlaces);

      // Create markers in background, don't wait for it
      WidgetsBinding.instance.addPostFrameCallback((_) {
        createPlaceMarkers(staggered: true);
      });
    } catch (e) {
      AppLoggerHelper.error('Error loading places for map: $e');
      displayedPlaces.clear();
    }
  }

  Future<void> createPlaceMarkers({bool staggered = false}) async {
    // Create a local set to avoid clearing the map while generating markers
    // This prevents flickering and ensures the map always shows something
    final newMarkers = <Marker>{};

    // Take a snapshot of places to avoid concurrent modification during async operations
    final placesToDisplay = displayedPlaces.toList();

    // Add current location marker if available
    if (currentLocation.value?.latitude != null) {
      // Get user profile URL if logged in
      String? userPhotoUrl;
      try {
        if (Get.isRegistered<UserController>()) {
          userPhotoUrl = UserController.instance.user.value.profilePicture;
        }
      } catch (e) {
        AppLoggerHelper.warning('Could not get user photo for map marker: $e');
      }

      final currentLocationMarker = Marker(
        markerId: const MarkerId('current_location'),
        position: LatLng(
          currentLocation.value!.latitude!,
          currentLocation.value!.longitude!,
        ),
        icon: await CustomMarkerGenerator.getCurrentLocationMarker(
          profileUrl: userPhotoUrl,
        ),
        infoWindow: InfoWindow(title: txt.yourLocation),
        zIndexInt: 1000,
        anchor: const Offset(0.5, 0.5),
      );
      newMarkers.add(currentLocationMarker);
    }

    // Add place markers
    for (final place in placesToDisplay) {
      try {
        if (place.latitude == 0.0 || place.longitude == 0.0) continue;

        final isSelected = selectedPlace.value?.id == place.id;
        final marker = Marker(
          markerId: MarkerId('place_${place.id}'),
          position: LatLng(place.latitude, place.longitude),
          infoWindow: InfoWindow(
            title: place.title,
            snippet: '${place.averageRating} ⭐ • ${place.address.shortAddress}',
            onTap: () => _onPlaceMarkerTapped(place),
          ),
          icon: await CustomMarkerGenerator.generatePlaceMarker(
            place,
            isSelected: isSelected,
          ),
          onTap: () => _onPlaceMarkerTapped(place),
          zIndexInt: isSelected ? 1000 : 1,
          anchor: const Offset(0.5, 1.0), // Anchor at bottom center for pointer
        );

        newMarkers.add(marker);
      } catch (e) {
        AppLoggerHelper.error('Error creating marker for ${place.title}: $e');
      }
    }

    // Atomically update the markers
    markers.assignAll(newMarkers);
  }

  void _addHighlightMarker(PlaceModel place) {
    final _ = MarkerId('highlighted_${place.id}');

    // Remove any existing highlight marker
    markers.removeWhere((m) => m.markerId.value.startsWith('highlighted_'));

    // Recreate the selected marker with highlighted style
    createPlaceMarkers(); // This will recreate all markers with proper selection state
  }

  void _onPlaceMarkerTapped(PlaceModel place) {
    selectedPlace.value = place;
    showBottomSheet.value = true;
    showLocationDetails.value = true;

    // Calculate distance from user to this place
    calculateDistanceToPlace();

    // Move camera to place with nice animation
    moveCameraToLatLng(LatLng(place.latitude, place.longitude), zoom: 16.0);

    // Update markers to show selection
    createPlaceMarkers();

    // Log for debugging
    AppLoggerHelper.info('Marker tapped: ${place.title}');
  }

  // Updated moveCameraToLatLng with optional zoom
  void moveCameraToLatLng(
    LatLng target, {
    double? zoom,
    double? bearing,
    double? tilt,
  }) {
    googleMapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: zoom ?? 15.0,
          bearing: bearing ?? 0,
          tilt: tilt ?? 0,
        ),
      ),
    );
  }

  /// Handle camera movement to update coordinates display and fetch places
  void onCameraMove(CameraPosition position) {
    currentMapCenter.value = position.target;
    currentZoomLevel.value = position.zoom;
    currentBearing.value = position.bearing;

    // Update tilt state if it changes significantly
    if ((position.tilt - (is3DEnabled.value ? 45.0 : 0.0)).abs() > 5.0) {
      is3DEnabled.value = position.tilt > 20.0;
    }

    // 1. Debounce reverse geocoding (City/Area name) - 400ms
    _mapMoveDebounceTimer?.cancel();
    _mapMoveDebounceTimer = Timer(const Duration(milliseconds: 400), () async {
      final name = await GooglePlacesService.getShortAddressFromLatLng(
        position.target,
      );
      if (name != null) {
        currentLocationName.value = name;
      }
    });

    // 2. Debounce place fetching (Map markers) - 1000ms
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(const Duration(milliseconds: 1000), () {
      _fetchPlacesForVisibleRegion();
    });
  }

  /// NEW: smart fetching of places in the current viewport
  Future<void> _fetchPlacesForVisibleRegion() async {
    try {
      if (googleMapController == null) return;

      final bounds = await googleMapController!.getVisibleRegion();
      final minLat = bounds.southwest.latitude;
      final maxLat = bounds.northeast.latitude;
      final minLng = bounds.southwest.longitude;
      final maxLng = bounds.northeast.longitude;

      // Don't fetch if zoomed out too far (country level) to save reads
      // Zoom 12 is approx town/city district level.
      if (currentZoomLevel.value < 10.0) {
        return;
      }

      final placeRepository = Get.find<PlaceRepository>();
      final newPlaces = await placeRepository.fetchPlacesInBounds(
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
      );

      AppLoggerHelper.info(
        '📍 Map moved: Found ${newPlaces.length} places in this area',
      );

      // Merge avoiding duplicates
      final currentIds = displayedPlaces.map((e) => e.id).toSet();
      final uniqueNewPlaces = newPlaces
          .where((p) => !currentIds.contains(p.id))
          .toList();

      if (uniqueNewPlaces.isNotEmpty) {
        displayedPlaces.addAll(uniqueNewPlaces);
        // Optimize: Only recreate markers if we actually added something
        createPlaceMarkers(staggered: true);
      }
    } catch (e) {
      debugPrint('Error fetching visible region: $e');
    }
  }

  /// Calculate distance from user location to selected place
  void calculateDistanceToPlace() {
    if (currentLocation.value == null || selectedPlace.value == null) {
      distanceToSelectedPlace.value = 0.0;
      return;
    }

    final userLat = currentLocation.value!.latitude!;
    final userLng = currentLocation.value!.longitude!;
    final placeLat = selectedPlace.value!.latitude;
    final placeLng = selectedPlace.value!.longitude;

    distanceToSelectedPlace.value = DirectionsService.calculateDistance(
      LatLng(userLat, userLng),
      LatLng(placeLat, placeLng),
    );
  }

  // --- ENHANCED SEARCH WITH PLACES INTEGRATION ---
  void onSearchQueryChanged(String query) {
    searchQuery.value = query;
    _searchDebounceTimer?.cancel();

    if (query.isEmpty) {
      searchSuggestions.clear();
      isSearching.value = false;
      _filterPlacesBySearch('');
      return;
    }

    isSearching.value = true;
    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performEnhancedSearch(query);
    });
  }

  void _filterPlacesBySearch(String query) {
    if (query.isEmpty) {
      displayedPlaces.assignAll(placeController.places);
    } else {
      final filtered = placeController.places.where((place) {
        return place.title.toLowerCase().contains(query.toLowerCase()) ||
            place.description.toLowerCase().contains(query.toLowerCase()) ||
            place.address.shortAddress.toLowerCase().contains(
              query.toLowerCase(),
            );
      }).toList();
      displayedPlaces.assignAll(filtered);
    }
    createPlaceMarkers();
  }

  // Enhanced search with database + Google API integration
  Future<void> _performEnhancedSearch(String query) async {
    try {
      final List<SearchSuggestion> allSuggestions = [];

      // 1. Search in our local database first
      final localPlaceSuggestions = _searchLocalPlaces(query);
      allSuggestions.addAll(localPlaceSuggestions);

      // 2. If we have few local results, search Google Places
      if (localPlaceSuggestions.length < 5) {
        try {
          final googleResults = await GooglePlacesService.searchPlaces(
            query,
            location: currentLocation.value != null
                ? LatLng(
                    currentLocation.value!.latitude!,
                    currentLocation.value!.longitude!,
                  )
                : null,
          );

          // Filter out duplicates with local results
          final uniqueGoogleResults = googleResults.where((googleSuggestion) {
            return !localPlaceSuggestions.any(
              (localSuggestion) =>
                  localSuggestion.title.toLowerCase() ==
                  googleSuggestion.title.toLowerCase(),
            );
          }).toList();

          allSuggestions.addAll(uniqueGoogleResults);
        } catch (e) {
          AppLoggerHelper.error('Google Places search error: $e');
        }
      }

      // 3. Add recent searches
      final recentMatches = recentSearches
          .where(
            (search) =>
                search.query.toLowerCase().contains(query.toLowerCase()),
          )
          .take(3)
          .map(
            (recent) => SearchSuggestion(
              id: recent.id,
              title: recent.query,
              subtitle: recent.address,
              type: 'recent',
              icon: 'history',
            ),
          )
          .toList();
      allSuggestions.addAll(recentMatches);

      // 4. Add current location option for relevant queries
      if (_isCurrentLocationQuery(query)) {
        allSuggestions.insert(
          0,
          SearchSuggestion(
            id: 'current_location',
            // title: 'Your Current Location',
            title: txt.currentLocation,
            // subtitle: 'Based on your device location',
            subtitle: txt.recommendationBasedOnLocation,
            type: 'current_location',
            icon: 'my_location',
          ),
        );
      }

      searchSuggestions.assignAll(allSuggestions);
      _saveToRecentSearches(query, type: 'search');
    } catch (e) {
      AppLoggerHelper.error('Enhanced search error: $e');
      searchSuggestions.clear();
    } finally {
      isSearching.value = false;
    }
  }

  // Future<void> _performEnhancedSearch(String query) async {
  //   try {
  //     final List<SearchSuggestion> allSuggestions = [];

  //     // 1. Search in our local database first (FAST)
  //     final localPlaceSuggestions = _searchLocalPlaces(query);
  //     allSuggestions.addAll(localPlaceSuggestions);

  //     // 2. Show local results immediately
  //     searchSuggestions.assignAll(allSuggestions);

  //     // 3. Then search Google Places in background (with timeout)
  //     if (localPlaceSuggestions.length < 5 && query.length > 2) {
  //       await _searchGooglePlacesInBackground(query, allSuggestions);
  //     }
  //   } catch (e) {
  //     AppLoggerHelper.error('Enhanced search error: $e');
  //   } finally {
  //     isSearching.value = false;
  //   }
  // }

  // Future<void> _searchGooglePlacesInBackground(
  //   String query,
  //   List<SearchSuggestion> allSuggestions,
  // ) async {
  //   try {
  //     final googleResults = await GooglePlacesService.searchPlaces(
  //       query,
  //       location: currentLocation.value != null
  //           ? LatLng(
  //               currentLocation.value!.latitude!,
  //               currentLocation.value!.longitude!,
  //             )
  //           : null,
  //     ).timeout(const Duration(seconds: 5)); // Add timeout

  //     // Filter out duplicates
  //     final uniqueGoogleResults = googleResults.where((googleSuggestion) {
  //       return !allSuggestions.any(
  //         (localSuggestion) =>
  //             localSuggestion.title.toLowerCase() ==
  //             googleSuggestion.title.toLowerCase(),
  //       );
  //     }).toList();

  //     allSuggestions.addAll(uniqueGoogleResults);
  //     searchSuggestions.assignAll(allSuggestions);
  //   } catch (e) {
  //     AppLoggerHelper.warning('Google Places search failed: $e');
  //   }
  // }

  bool _isCurrentLocationQuery(String query) {
    final locationKeywords = [
      'current',
      'my location',
      'near me',
      'nearby',
      'around me',
      'close to me',
    ];
    return locationKeywords.any(
      (keyword) => query.toLowerCase().contains(keyword),
    );
  }

  // Improved local places search
  List<SearchSuggestion> _searchLocalPlaces(String query) {
    if (query.isEmpty) return [];

    final results = placeController.places.where((place) {
      final searchableText =
          '''
      ${place.title} 
      ${place.description} 
      ${place.address.shortAddress}
      ${place.tags?.join(' ') ?? ''}
      ${_getCategoryName(place.categoryId)}
    '''
              .toLowerCase();

      return searchableText.contains(query.toLowerCase());
    }).toList();

    // Sort by relevance (title matches first, then description, then address)
    results.sort((a, b) {
      final aTitleMatch = a.title.toLowerCase().contains(query.toLowerCase());
      final bTitleMatch = b.title.toLowerCase().contains(query.toLowerCase());

      if (aTitleMatch && !bTitleMatch) return -1;
      if (!aTitleMatch && bTitleMatch) return 1;

      return a.title.compareTo(b.title);
    });

    return results
        .map((place) => SearchSuggestion.fromPlaceModel(place))
        .toList();
  }

  String _getCategoryName(String categoryId) {
    try {
      final category = categoryController.allCategories.firstWhere(
        (cat) => cat.id == categoryId,
        orElse: () => CategoryModel.empty(),
      );
      return category.name;
    } catch (e) {
      return '';
    }
  }

  // --- CATEGORY FILTERING ---
  void filterByCategory(String categoryId) {
    try {
      selectedCategoryId.value = categoryId;

      // Use the central applyFilters method to ensure all filters (distance, area, etc.)
      // are respected along with the category.
      applyFilters();

      // Zoom logic is now handled in applyFilters or can be kept here if specific to category selection
      // But strictly speaking, if we just filter, we might want to zoom to fit results
      if (displayedPlaces.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 100), () {
          final bounds = _createBoundsForPlaces(displayedPlaces);
          _zoomToBounds(bounds);
        });
      } else if (categoryId.isNotEmpty) {
        AppLoaders.warningSnackBar(
          title: txt.noPlacesFound,
          message: txt.noPlacesFoundForCategory,
        );
      }
    } catch (e) {
      AppLoggerHelper.error('Category filtering error: $e');
      AppLoaders.errorSnackBar(
        title: txt.filterError,
        message: txt.couldNotFilterPlaces,
      );
    }
  }

  double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0; // Earth's radius in meters

    final lat1Rad = _degreesToRadians(lat1);
    final lat2Rad = _degreesToRadians(lat2);
    final deltaLatRad = _degreesToRadians(lat2 - lat1);
    final deltaLonRad = _degreesToRadians(lon2 - lon1);

    final a =
        sin(deltaLatRad / 2) * sin(deltaLatRad / 2) +
        cos(lat1Rad) *
            cos(lat2Rad) *
            sin(deltaLonRad / 2) *
            sin(deltaLonRad / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // --- ADVANCED FILTERING ---
  void setMinRating(double rating) {
    searchFilters.value = searchFilters.value.copyWith(minRating: rating);
  }

  void setFeaturedOnly(bool featured) {
    searchFilters.value = searchFilters.value.copyWith(featuredOnly: featured);
  }

  void setSelectedCreator(String? creatorId) {
    searchFilters.value = searchFilters.value.copyWith(
      selectedCreatorId: creatorId,
    );
  }

  void setSortBy(String sortBy) {
    searchFilters.value = searchFilters.value.copyWith(sortBy: sortBy);
  }

  void applyFilters() {
    isLoading.value = true;
    try {
      final filters = searchFilters.value;

      // Start with all places or category text search
      List<PlaceModel> basePlaces = [];
      if (selectedCategoryId.value.isNotEmpty) {
        basePlaces = placeController.places
            .where((p) => p.categoryId == selectedCategoryId.value)
            .toList();
      } else {
        basePlaces = placeController.places;
      }

      // Apply filters
      var filtered = basePlaces.where((place) {
        // 1. Min Rating
        if (filters.minRating > 0 && place.averageRating < filters.minRating) {
          return false;
        }

        // 2. Featured Only
        if (filters.featuredOnly && (place.isFeatured != true)) {
          return false;
        }

        // 3. Creator
        if ((filters.selectedCreatorId ?? '').isNotEmpty &&
            place.userId != filters.selectedCreatorId) {
          return false;
        }

        // 4. Country & City (Case-insensitive & Any logic)
        final filterCountry = (filters.selectedCountry ?? '')
            .toLowerCase()
            .trim();
        final filterCity = (filters.selectedCity ?? '').toLowerCase().trim();

        // Country
        if (filterCountry.isNotEmpty &&
            filterCountry != 'any country' && // "Any Country" logic
            place.address.country.toLowerCase().trim() != filterCountry) {
          return false;
        }

        // City
        if (filterCity.isNotEmpty &&
            place.address.city.toLowerCase().trim() != filterCity) {
          return false;
        }

        // 4. Quick Filters (Legacy support if they are still separate toggles)
        if (filters.highestRatedOnly && place.averageRating < 4.5) return false;
        // if (filters.nearbyOnly) ... handled by distance check below

        return true;
      }).toList();

      // 5. Distance Filter
      if (currentLocation.value != null &&
          (filters.enableDistanceFilter || filters.nearbyOnly)) {
        final userLat = currentLocation.value!.latitude!;
        final userLng = currentLocation.value!.longitude!;
        final radius = filters.nearbyOnly
            ? 5000.0
            : (filters.radiusInMeters ??
                  50000.0); // Default to 50km if null radius but enabled

        filtered = filtered.where((place) {
          if (place.latitude == 0.0 || place.longitude == 0.0) return false;
          final dist = _calculateDistance(
            userLat,
            userLng,
            place.latitude,
            place.longitude,
          );
          return dist <= radius;
        }).toList();
      }

      // 6. Area Filter
      if (filters.enableAreaFilter && filters.areaBounds != null) {
        filtered = filtered.where((place) {
          return filters.areaBounds!.contains(
            LatLng(place.latitude, place.longitude),
          );
        }).toList();
      }

      // 7. Sorting
      _applySorting(filtered, filters.sortBy);

      displayedPlaces.assignAll(filtered);
      createPlaceMarkers();

      if (filtered.isNotEmpty) {
        final bounds = _createBoundsForPlaces(filtered);
        _zoomToBounds(bounds);
      } else {
        AppLoaders.warningSnackBar(
          title: txt.noPlacesFound,
          message: txt.tryAdjustingFilters,
        );
      }

      // Update global count matching this category (if any)
      fetchTotalPlacesCount(categoryId: selectedCategoryId.value);
    } catch (e) {
      AppLoggerHelper.error('Error applying filters: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _applySorting(List<PlaceModel> places, String sortBy) {
    switch (sortBy) {
      case 'highest_rated':
        places.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case 'most_popular': // approximation by view count or reviews
        places.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        break;
      case 'newest':
        // Assuming we have a date field or just by ID logic if chronological
        // If no date, maybe keep current order or sort by ID
        break;
      case 'relevance':
      default:
        // Keep default order or sort by distance if location available
        if (currentLocation.value != null) {
          final userLat = currentLocation.value!.latitude!;
          final userLng = currentLocation.value!.longitude!;
          places.sort((a, b) {
            final distA = _calculateDistance(
              userLat,
              userLng,
              a.latitude,
              a.longitude,
            );
            final distB = _calculateDistance(
              userLat,
              userLng,
              b.latitude,
              b.longitude,
            );
            return distA.compareTo(distB);
          });
        }
        break;
    }
  }

  // Enhanced nearby places with radius filtering
  Future<void> loadNearbyPlaces({double? customRadius}) async {
    if (currentLocation.value == null) {
      AppLoaders.warningSnackBar(
        // title: 'Location Required',
        // message: 'Please wait for your location to load',
        title: txt.locationRequired,
        message: txt.pleaseWaitForLocation,
      );
      return;
    }

    try {
      isLoading.value = true;
      final currentLatLng = LatLng(
        currentLocation.value!.latitude!,
        currentLocation.value!.longitude!,
      );

      // Use custom radius or default
      final radius = customRadius ?? searchRadius.value;

      // Filter places within radius
      final nearby = displayedPlaces.where((place) {
        if (place.latitude == 0.0 || place.longitude == 0.0) return false;

        final distance = _calculateDistance(
          currentLatLng.latitude,
          currentLatLng.longitude,
          place.latitude,
          place.longitude,
        );
        return distance <= radius;
      }).toList();

      // Sort by distance
      nearby.sort((a, b) {
        final distanceA = _calculateDistance(
          currentLatLng.latitude,
          currentLatLng.longitude,
          a.latitude,
          a.longitude,
        );
        final distanceB = _calculateDistance(
          currentLatLng.latitude,
          currentLatLng.longitude,
          b.latitude,
          b.longitude,
        );
        return distanceA.compareTo(distanceB);
      });

      nearbyPlaces.assignAll(nearby);

      AppLoggerHelper.info(
        'Found ${nearbyPlaces.length} nearby places within ${radius}m',
      );

      // Show results
      if (nearbyPlaces.isNotEmpty) {
        // Create bounds to show all nearby places
        final bounds = _createBoundsForPlaces(nearbyPlaces);
        _zoomToBounds(bounds);

        AppLoaders.successSnackBar(
          // 'Nearby Places',
          // 'Found ${nearbyPlaces.length} places nearby',
          title: txt.nearbyPlaces, // Instead of 'Nearby Places'
          message: txt.foundPlacesNearby(nearbyPlaces.length),
        );
      } else {
        AppLoaders.warningSnackBar(
          // 'No Places Found',
          // 'No places found within ${(radius / 1000).toStringAsFixed(1)}km',
          title: txt.noPlacesFound,
          message: txt.noPlacesFoundWithinDistance(
            radius / 1000,
          ), // Instead of hardcoded text
        );
      }
    } catch (e) {
      AppLoggerHelper.error('Error loading nearby places: $e');
      AppLoaders.errorSnackBar(
        // 'Error',
        // 'Could not load nearby places',
        // backgroundColor: AppColors.error,
        title: txt.error,
        message: txt.errorLoadingNearbyPlaces,
      );
    } finally {
      isLoading.value = false;
    }
  }

  LatLngBounds _createBoundsForPlaces(List<PlaceModel> places) {
    double? minLat, maxLat, minLng, maxLng;

    for (final place in places) {
      if (place.latitude == 0.0 || place.longitude == 0.0) continue;

      minLat = minLat == null ? place.latitude : min(minLat, place.latitude);
      maxLat = maxLat == null ? place.latitude : max(maxLat, place.latitude);
      minLng = minLng == null ? place.longitude : min(minLng, place.longitude);
      maxLng = maxLng == null ? place.longitude : max(maxLng, place.longitude);
    }

    // Add padding
    const padding = 0.01;
    minLat = (minLat ?? 0) - padding;
    maxLat = (maxLat ?? 0) + padding;
    minLng = (minLng ?? 0) - padding;
    maxLng = (maxLng ?? 0) + padding;

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  Future<void> _zoomToBounds(LatLngBounds bounds) async {
    final controller = await mapControllerCompleter.future;
    final cameraUpdate = CameraUpdate.newLatLngBounds(bounds, 100);
    await controller.animateCamera(cameraUpdate);
  }

  // --- SUGGESTION SELECTION HANDLING ---
  Future<void> onSuggestionSelected(SearchSuggestion suggestion) async {
    searchQuery.value = suggestion.title;
    searchController.text = suggestion.title;
    searchSuggestions.clear();
    isSearching.value = false;

    _saveToRecentSearches(
      suggestion.title,
      type: suggestion.type,
      placeId: suggestion.placeId,
      location: suggestion.location,
      address: suggestion.subtitle,
    );

    try {
      switch (suggestion.type) {
        case 'current_location':
          moveToCurrentLocation();
          break;

        case 'local_place':
          // Find and select the local place
          final place = displayedPlaces.firstWhere(
            (p) => p.id == suggestion.id,
            orElse: () => PlaceModel.empty(),
          );
          if (place.id.isNotEmpty) {
            _onPlaceMarkerTapped(place);
          }
          break;

        case 'google_place':
          await _handleGooglePlaceSuggestion(suggestion);
          break;

        case 'address':
          await _handleAddressSuggestion(suggestion);
          break;

        case 'recent':
          onSearchQueryChanged(suggestion.title);
          break;
      }
    } catch (e) {
      AppLoggerHelper.error('Suggestion selection error: $e');
      AppLoaders.errorSnackBar(
        // 'Error',
        // 'Could not load location details',
        title: txt.error,
        message: txt.errorLoadingLocationDetails,
      );
    }
  }

  Future<void> _handleGooglePlaceSuggestion(SearchSuggestion suggestion) async {
    if (suggestion.placeId != null) {
      final details = await GooglePlacesService.getPlaceDetails(
        suggestion.placeId!,
      );
      if (details != null) {
        moveCameraToLatLng(details.location);
        _addMarkerForLocation(details.location, details.name);

        // Create a temporary place from Google Places data
        final tempPlace = _createTemporaryPlaceFromGoogleDetails(
          details,
          suggestion,
        );
        _showPlaceDetails(tempPlace);
      }
    } else if (suggestion.location != null) {
      moveCameraToLatLng(suggestion.location!);
      _addMarkerForLocation(suggestion.location!, suggestion.title);

      final tempPlace = _createTemporaryPlaceFromSuggestion(suggestion);
      _showPlaceDetails(tempPlace);
    }
  }

  Future<void> _handleAddressSuggestion(SearchSuggestion suggestion) async {
    if (suggestion.location != null) {
      moveCameraToLatLng(suggestion.location!);
      _addMarkerForLocation(suggestion.location!, suggestion.title);

      final address = await GooglePlacesService.getAddressFromLatLng(
        suggestion.location!,
      );
      final tempPlace = _createTemporaryPlaceFromSuggestion(
        suggestion,
        address: address,
      );
      _showPlaceDetails(tempPlace);
    }
  }

  PlaceModel _createTemporaryPlaceFromSuggestion(
    SearchSuggestion suggestion, {
    String? address,
  }) {
    return PlaceModel(
      id: 'temp_${suggestion.id}',
      title: suggestion.title,
      description: address ?? suggestion.subtitle ?? 'Location from search',
      address: AddressModel(
        id: 'temp_address_${suggestion.id}',
        name: suggestion.title,
        phoneNumber: '',
        street: _extractStreetFromAddress(address ?? suggestion.subtitle ?? ''),
        city: _extractCityFromAddress(address ?? suggestion.subtitle ?? ''),
        state: '',
        postalCode: '',
        country: _extractCountryFromAddress(
          address ?? suggestion.subtitle ?? '',
        ),
        latitude: suggestion.location?.latitude ?? 0.0,
        longitude: suggestion.location?.longitude ?? 0.0,
      ),
      categoryId: 'other',
      averageRating: suggestion.rating ?? 0.0,
      reviewsCount: suggestion.reviewCount ?? 0,
      userId: 'search_system',
      thumbnail: suggestion.photoReference != null
          ? GooglePlacesService.getPlacePhotoUrl(suggestion.photoReference!)
          : '',
      isFeatured: false,
      creatorName: 'Search Result',
      creatorAvatarUrl: '',
      likeCount: 0,
      followerCount: 0,
    );
  }

  PlaceModel _createTemporaryPlaceFromGoogleDetails(
    GooglePlaceDetails details,
    SearchSuggestion suggestion,
  ) {
    return PlaceModel(
      id: 'google_${details.placeId ?? suggestion.id}',
      title: details.name,
      description: details.address ?? 'Google Places location',
      address: AddressModel(
        id: 'google_address_${details.placeId}',
        name: details.name,
        phoneNumber: details.formattedPhoneNumber ?? '',
        street: _extractStreetFromAddress(details.address ?? ''),
        city: _extractCityFromAddress(details.address ?? ''),
        state: '',
        postalCode: '',
        country: _extractCountryFromAddress(details.address ?? ''),
        latitude: details.location.latitude,
        longitude: details.location.longitude,
      ),
      categoryId: details.category ?? 'other',
      averageRating: details.rating ?? 0.0,
      reviewsCount: details.totalRatings ?? 0,
      userId: 'google_places',
      thumbnail: details.photos.isNotEmpty ? details.photos.first : '',
      isFeatured: false,
      creatorName: 'Google Places',
      creatorAvatarUrl: '',
      likeCount: 0,
      followerCount: 0,
    );
  }

  void _showPlaceDetails(PlaceModel place) {
    selectedPlace.value = place;
    showBottomSheet.value = true;
    showLocationDetails.value = true;

    if (place.latitude != 0.0 && place.longitude != 0.0) {
      _addHighlightMarker(place);
    }
  }

  // --- VOICE SEARCH FUNCTIONALITY ---
  void startListening() async {
    if (await speech.hasPermission && !isListening.value) {
      isListening.value = true;
      speechText.value = '';
      speech.listen(
        onResult: (result) {
          speechText.value = result.recognizedWords;
          if (result.finalResult) {
            searchController.text = result.recognizedWords;
            onSearchQueryChanged(result.recognizedWords);
            isListening.value = false;
          }
        },
        listenFor: const Duration(seconds: 30),
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } else {
      final status = await speech.initialize();
      if (status) {
        startListening();
      }
    }
  }

  void stopListening() {
    isListening.value = false;
    speech.stop();
  }

  // --- MAP FUNCTIONALITY ---
  void onMapCreated(GoogleMapController controller) async {
    if (!mapControllerCompleter.isCompleted) {
      googleMapController = controller;
      mapControllerCompleter.complete(controller);

      await Future.delayed(const Duration(milliseconds: 1000));
      _performInitialMapSetup();
    }
  }

  void _performInitialMapSetup() {
    if (_isInitialMapSetupComplete) return;

    // If we have an initial place to show, prioritize it
    if (initialPlace != null) {
      // Ensure the place is in the displayed list so a marker is created
      if (!displayedPlaces.any((p) => p.id == initialPlace!.id)) {
        displayedPlaces.add(initialPlace!);
      }

      selectedPlace.value = initialPlace;
      showBottomSheet.value = true;

      // Move camera to the place location
      if (initialPlace!.latitude != 0.0 && initialPlace!.longitude != 0.0) {
        final target = LatLng(initialPlace!.latitude, initialPlace!.longitude);
        moveCameraToLatLng(target, zoom: 16.0);
      }

      // Recreate markers to show the selected state
      createPlaceMarkers();

      // Clear initialPlace after handling
      initialPlace = null;
    } else {
      // Default behavior: move to current location
      final targetLocation = currentLocation.value;
      if (targetLocation?.latitude != null) {
        final target = LatLng(
          targetLocation!.latitude!,
          targetLocation.longitude!,
        );
        moveCameraToLatLng(target);
      }
    }

    _isInitialMapSetupComplete = true;
  }

  void setInitialPlace(PlaceModel place) {
    initialPlace = place;
    _isInitialMapSetupComplete = false;

    // If map is already created, trigger setup immediately
    if (googleMapController != null) {
      _performInitialMapSetup();
    }
  }

  void moveToCurrentLocation() {
    if (currentLocation.value?.latitude != null) {
      final latLng = LatLng(
        currentLocation.value!.latitude!,
        currentLocation.value!.longitude!,
      );
      // Zoom level 16.0 for closer view
      moveCameraToLatLng(latLng, zoom: 16.0);
    }
  }

  void onMapTap(LatLng position) {
    if (!showBottomSheet.value) {
      pickedLocation.value = position;
      _updateSelectionMarker(position);
      _getLocationName(position.latitude, position.longitude);
    }
  }

  // Animate marker selection
  void animateToPlace(PlaceModel place) {
    if (place.latitude == 0.0 || place.longitude == 0.0) return;

    // Move camera to place
    moveCameraToLatLng(LatLng(place.latitude, place.longitude));

    // Highlight the place
    _onPlaceMarkerTapped(place);

    // Add bounce animation
    _bounceMarker(place.id);
  }

  void _bounceMarker(String placeId) {
    // You can implement a simple bounce effect by scaling the marker
    // This would require recreating the marker with different sizes
    // For now, we'll just ensure it's properly highlighted
    createPlaceMarkers();
  }

  void _updateSelectionMarker(LatLng position) async {
    const markerId = MarkerId('selectedLocation');
    final selectionMarker = Marker(
      markerId: markerId,
      position: position,
      icon: await CustomMarkerGenerator.getSelectedLocationMarker(),
      // infoWindow: const InfoWindow(title: 'Selected Location'),
      infoWindow: InfoWindow(title: txt.selectedLocation),
      zIndexInt: 1000,
      anchor: const Offset(0.5, 1.0),
    );

    markers.removeWhere((m) => m.markerId == markerId);
    markers.add(selectionMarker);
    markers.refresh();
  }

  void _addMarkerForLocation(LatLng location, String title) {
    final markerId = MarkerId(
      'search_result_${location.latitude}_${location.longitude}',
    );
    final marker = Marker(
      markerId: markerId,
      position: location,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(title: title),
    );

    markers.removeWhere((m) => m.markerId == markerId);
    markers.add(marker);
    markers.refresh();
  }

  // --- LOCATION SERVICES ---
  void getCurrentLocation() async {
    final location = Location();

    try {
      // Check if location service is enabled
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          AppLoggerHelper.error('Location services are disabled');
          AppLoaders.warningSnackBar(
            title: txt.locationRequired,
            message: 'Please enable location services to use this feature',
          );
          return;
        }
      }

      // Check permissions
      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          AppLoggerHelper.error('Location permission denied');
          AppLoaders.warningSnackBar(
            title: txt.locationRequired,
            message: 'Please grant location permission to continue',
          );
          return;
        }
      }

      // Configure location settings for better performance
      await location.changeSettings(
        accuracy: LocationAccuracy.high,
        interval: 1000, // Update every second
        distanceFilter: 10, // Update every 10 meters
      );

      // Get initial location with timeout
      LocationData? newLocationData;
      try {
        newLocationData = await location.getLocation().timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            AppLoggerHelper.warning(
              'Location fetch timeout, using last known location',
            );
            throw TimeoutException('Location fetch timeout');
          },
        );

        currentLocation.value = newLocationData;
        pickedLocation.value = LatLng(
          newLocationData.latitude!,
          newLocationData.longitude!,
        );

        if (!_isInitialMapSetupComplete) {
          _performInitialMapSetup();
        }

        // Get location name in background
        _getLocationName(newLocationData.latitude!, newLocationData.longitude!);
      } on TimeoutException {
        AppLoggerHelper.error('Location fetch timed out');
        // Try to use cached location if available
        final cachedLocation = await location.getLocation();
        if (cachedLocation.latitude != null) {
          currentLocation.value = cachedLocation;
          pickedLocation.value = LatLng(
            cachedLocation.latitude!,
            cachedLocation.longitude!,
          );
        }
      }
      // Update UI immediately
      if (!_isInitialMapSetupComplete) {
        _performInitialMapSetup();
      }

      // Set up location updates stream
      _locationSubscription = location.onLocationChanged.listen(
        (newLocation) {
          currentLocation.value = newLocation;
          if (googleMapController != null && _isInitialMapSetupComplete) {
            // Update location name less frequently to avoid too many API calls
            _getLocationName(newLocation.latitude!, newLocation.longitude!);
          }
        },
        onError: (error) {
          AppLoggerHelper.error('Live Location Stream Error: $error');
        },
      );
    } catch (e) {
      AppLoggerHelper.error('Location initialization error: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: 'Could not get your location. Please try again.',
      );
    }
  }

  /// -- Fetch Total Places in Database
  Future<void> fetchTotalPlacesCount({String? categoryId}) async {
    try {
      final count = await PlaceRepository.instance.getTotalPlaceCount(
        categoryId: categoryId,
      );
      totalPlacesCount.value = count;
    } catch (e) {
      AppLoggerHelper.error('Error fetching total places count: $e');
    }
  }

  Future<void> _getLocationName(double latitude, double longitude) async {
    try {
      // 1. Get short address for the reactive UI field
      final shortAddress = await GooglePlacesService.getShortAddressFromLatLng(
        LatLng(latitude, longitude),
      );
      currentLocationName.value = shortAddress ?? '';

      // 2. Get full address for the legacy locationName field
      final fullAddress = await GooglePlacesService.getAddressFromLatLng(
        LatLng(latitude, longitude),
      );
      locationName.value = fullAddress ?? txt.unknownLocation;
    } catch (e) {
      AppLoggerHelper.error('Reverse Geocoding Error: $e');
      locationName.value = txt.locationNameNotFound;
    }
  }

  // --- PREMIUM MAP CONTROLS ---
  Future<void> resetCompass() async {
    if (googleMapController == null) return;

    await googleMapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: currentMapCenter.value ?? const LatLng(13.562703, 44.021232),
          zoom: currentZoomLevel.value,
          bearing: 0,
          tilt: is3DEnabled.value ? 45.0 : 0,
        ),
      ),
    );
    currentBearing.value = 0;
  }

  Future<void> toggle3DView() async {
    if (googleMapController == null) return;

    is3DEnabled.value = !is3DEnabled.value;
    final tilt = is3DEnabled.value ? 45.0 : 0.0;

    await googleMapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: currentMapCenter.value ?? const LatLng(13.562703, 44.021232),
          zoom: currentZoomLevel.value,
          bearing: currentBearing.value,
          tilt: tilt,
        ),
      ),
    );
  }

  // --- UI CONTROLS ---
  void changeMapType(MapType newType) async {
    currentMapType.value = newType;
    final isDark = AppHelperFunctions.isDarkMode(Get.context!);

    // As a "high-end professional" developer, we apply the custom style
    // even for Hybrid/Terrain/Satellite because while it doesn't change
    // the "photo" layer, it DOES correctly color the labels and roads
    // drawn on top.
    if (isDark) {
      currentMapStyle.value = MapStyles.obergineDarkMapStyle;
    } else {
      currentMapStyle.value = MapStyles.lightMapStyle;
    }
  }

  void toggleMapDetail(MapDetail detail) {
    if (enabledMapDetails.contains(detail)) {
      enabledMapDetails.remove(detail);
    } else {
      enabledMapDetails.add(detail);
    }
    enabledMapDetails.refresh();
  }

  MapType get googleMapType {
    switch (currentMapType.value) {
      case MapType.satellite:
        return MapType.satellite;
      case MapType.terrain:
        return MapType.terrain;
      case MapType.hybrid:
        return MapType.hybrid;
      default:
        return MapType.normal;
    }
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    searchSuggestions.clear();
    isSearching.value = false;
    showLocationDetails.value = false;
    selectedPlace.value = null;
    showBottomSheet.value = false;

    // Remove search result markers but keep place markers
    markers.removeWhere((m) => m.markerId.value.startsWith('search_result'));
    markers.refresh();

    // Reset to show all places
    displayedPlaces.assignAll(placeController.places);
    createPlaceMarkers();
  }

  // --- RECENT SEARCHES ---
  void _saveToRecentSearches(
    String query, {
    String type = 'search',
    String? placeId,
    LatLng? location,
    String? address,
  }) {
    final recent = RecentSearch(
      id: const Uuid().v4(),
      query: query,
      placeId: placeId,
      location: location,
      address: address,
      timestamp: DateTime.now(),
      type: type,
    );

    recentSearches.insert(0, recent);
    if (recentSearches.length > 20) {
      recentSearches.removeLast();
    }
  }

  void _loadRecentSearches() {
    // Load from storage or use sample searches from various categories
    // In production, this would load from local storage
    final sampleSearches = <RecentSearch>[];

    // Get a diverse set of places from different categories
    final categorizedPlaces = <String, List<PlaceModel>>{};
    for (final place in placeController.places.take(20)) {
      if (!categorizedPlaces.containsKey(place.categoryId)) {
        categorizedPlaces[place.categoryId] = [];
      }
      if (categorizedPlaces[place.categoryId]!.length < 2) {
        categorizedPlaces[place.categoryId]!.add(place);
      }
    }

    // Create recent searches from diverse places
    int index = 0;
    for (final entry in categorizedPlaces.entries.take(5)) {
      for (final place in entry.value) {
        sampleSearches.add(
          RecentSearch(
            id: 'recent_${index++}',
            query: place.title,
            placeId: place.id,
            location: LatLng(place.latitude, place.longitude),
            address: place.address.shortAddress,
            type: 'place',
            timestamp: DateTime.now().subtract(Duration(hours: index)),
          ),
        );
      }
    }

    recentSearches.addAll(sampleSearches);
  }

  // --- PICKER MODE FUNCTIONALITY ---
  void savePickedLocation() {
    if (pickedLocation.value == null) return;

    final LatLng position = pickedLocation.value!;

    final newMapAddress = AddressModel(
      id: 'Map_${const Uuid().v4()}',
      name: locationName.value.isNotEmpty
          ? locationName.value
          : txt.mapLocation,
      phoneNumber: 'N/A',
      street: _extractStreetFromAddress(locationName.value),
      city: _extractCityFromAddress(locationName.value),
      state: '',
      postalCode: '',
      country: _extractCountryFromAddress(locationName.value),
      latitude: position.latitude,
      longitude: position.longitude,
      selectedAddress: true,
    );

    Get.back(result: newMapAddress);
  }

  String _extractStreetFromAddress(String address) {
    if (address.isEmpty) return '';
    final parts = address.split(',');
    return parts.isNotEmpty ? parts.first.trim() : '';
  }

  String _extractCityFromAddress(String address) {
    if (address.isEmpty) return '';
    final parts = address.split(',');
    return parts.length > 1 ? parts[1].trim() : '';
  }

  String _extractCountryFromAddress(String address) {
    if (address.isEmpty) return '';
    final parts = address.split(',');
    return parts.isNotEmpty ? parts.last.trim() : '';
  }

  // --- DIRECTIONS & ROUTING ---

  /// Fetch and display directions to a place
  Future<void> getDirectionsToPlace(PlaceModel place) async {
    if (currentLocation.value == null) {
      AppLoaders.warningSnackBar(
        title: txt.locationRequired,
        message: txt.pleaseWaitForLocation,
      );
      return;
    }

    try {
      isLoadingDirections.value = true;

      final origin = LatLng(
        currentLocation.value!.latitude!,
        currentLocation.value!.longitude!,
      );
      final destination = LatLng(place.latitude, place.longitude);

      final directions = await DirectionsService.getDirections(
        origin: origin,
        destination: destination,
        alternatives: true,
      );

      if (directions != null && directions.routes.isNotEmpty) {
        currentDirections.value = directions;
        showDirections.value = true;
        selectedRouteIndex.value = 0;

        // Draw polyline for the first route
        _drawRoutePolyline(directions.routes[0]);

        // Zoom to show the entire route
        _zoomToBounds(directions.routes[0].bounds);

        AppLoaders.successSnackBar(
          title: txt.directionsFound,
          message: txt.routeReady(place.title),
        );
      } else {
        AppLoaders.warningSnackBar(
          title: txt.noRouteFound,
          message: txt.couldNotFindRoute,
        );
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching directions: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.couldNotFetchDirections,
      );
    } finally {
      isLoadingDirections.value = false;
    }
  }

  Future<void> updateMapStyle(bool isDark) async {
    try {
      // if (googleMapController == null) return;

      if (isDark) {
        if (currentMapType.value != MapType.satellite) {
          // التغيير الذي ناقشناه سابقاً لضمان دعم كل الأنواع
          // await googleMapController?.setMapStyle(MapStyles.darkMapStyle);
          // await googleMapController?.setMapStyle(MapStyles.obergineDarkMapStyle);
          currentMapStyle.value = MapStyles.obergineDarkMapStyle;
        } else {
          // await googleMapController?.setMapStyle(MapStyles.lightMapStyle);
          currentMapStyle.value = MapStyles.lightMapStyle;
        }
      } else {
        // await googleMapController?.setMapStyle(MapStyles.lightMapStyle);
        currentMapStyle.value = MapStyles.lightMapStyle;
      }

      // if (googleMapController != null) {
      //   googleMapController!.setMapStyle(currentMapStyle.value);
      // }
    } catch (e) {
      debugPrint("حدث خطأ أثناء تحديث الستايل: $e");
    }
  }

  /// Draw polyline for a route
  void _drawRoutePolyline(RouteModel route) {
    polylines.clear();
    final polylineColor = AppHelperFunctions.isDarkMode(Get.context!)
        ? AppColors.secondary
        : AppColors.primaryRouteColor;
    final polyline = Polyline(
      polylineId: const PolylineId('main_route'),
      points: route.polylinePoints,
      // color: AppColors.activeRouteColor,
      color: polylineColor,
      width: AppColors.routePolylineWidth,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    );

    polylines.add(polyline);
    polylines.refresh();
  }

  /// Clear directions and polylines
  void clearDirections() {
    currentDirections.value = null;
    showDirections.value = false;
    polylines.clear();
    selectedRouteIndex.value = 0;
  }

  /// Switch to alternative route
  void selectRoute(int index) {
    if (currentDirections.value != null &&
        index < currentDirections.value!.routes.length) {
      selectedRouteIndex.value = index;
      _drawRoutePolyline(currentDirections.value!.routes[index]);
      _zoomToBounds(currentDirections.value!.routes[index].bounds);
    }
  }

  /// Set distance radius filter
  void setDistanceRadius(double? radiusInMeters) {
    if (radiusInMeters == null) {
      // Clear distance filter
      searchFilters.value = searchFilters.value.copyWith(
        radiusInMeters: null,
        enableDistanceFilter: false,
      );
    } else {
      searchFilters.value = searchFilters.value.copyWith(
        radiusInMeters: radiusInMeters,
        enableDistanceFilter: true,
      );
    }
  }

  /// Toggle area filter (search in visible map bounds)
  // void toggleAreaFilter() {
  //   final currentValue = searchFilters.value.enableAreaFilter;
  //   if (!currentValue && googleMapController != null) {
  //     // Enable: Get current map bounds
  //     googleMapController!.getVisibleRegion().then((bounds) {
  //       searchFilters.value = searchFilters.value.copyWith(
  //         areaBounds: bounds,
  //         enableAreaFilter: true,
  //       );
  //       applyFilters(); // Apply filters immediately after enabling
  //     });
  //   } else {
  //     // Disable
  //     searchFilters.value = searchFilters.value.copyWith(
  //       areaBounds: null,
  //       enableAreaFilter: false,
  //     );
  //     applyFilters(); // Apply filters immediately after disabling
  //   }
  // }
  /// Toggle area filter (search in visible map bounds)
  void toggleAreaFilter() async {
    final currentValue = searchFilters.value.enableAreaFilter;

    if (!currentValue && googleMapController != null) {
      try {
        // 1. محاولة جلب المنطقة المرئية مع معالجة الخطأ
        final bounds = await googleMapController!.getVisibleRegion();

        searchFilters.value = searchFilters.value.copyWith(
          areaBounds: bounds,
          enableAreaFilter: true,
        );
        applyFilters();
      } catch (e) {
        // 2. إذا فشل الاتصال بالقناة (بسبب Rebuild أو غيره)
        debugPrint("تعذر جلب حدود الخريطة حالياً: $e");

        // اختيار اختياري: يمكنك إظهار رسالة بسيطة للمستخدم
        // Get.snackbar("تنبيه", "الخريطة قيد التحديث، يرجى المحاولة مرة أخرى");
      }
    } else {
      // Disable
      searchFilters.value = searchFilters.value.copyWith(
        areaBounds: null,
        enableAreaFilter: false,
      );
      applyFilters();
    }
  }

  /// Toggle nearby filter
  void toggleNearbyFilter() {
    searchFilters.value = searchFilters.value.copyWith(
      nearbyOnly: !searchFilters.value.nearbyOnly,
    );
    applyFilters();
  }

  /// Toggle highest rated filter
  void toggleHighestRatedFilter() {
    searchFilters.value = searchFilters.value.copyWith(
      highestRatedOnly: !searchFilters.value.highestRatedOnly,
    );
    applyFilters();
  }

  /// Toggle most popular filter
  void toggleMostPopularFilter() {
    searchFilters.value = searchFilters.value.copyWith(
      mostPopularOnly: !searchFilters.value.mostPopularOnly,
    );
    applyFilters();
  }

  /// Toggle recently added filter
  void toggleRecentlyAddedFilter() {
    searchFilters.value = searchFilters.value.copyWith(
      recentlyAddedOnly: !searchFilters.value.recentlyAddedOnly,
    );
    applyFilters();
  }

  /// Clear all filters
  void clearAllFilters() {
    searchFilters.value = SearchFilterModel.empty();
    selectedCategoryId.value = '';
    _updateAvailableCities();
    applyFilters();
  }

  @override
  void onClose() {
    // Force stop loading when screen closes
    isLoading.value = false;

    searchController.dispose();
    _locationSubscription?.cancel();
    _searchDebounceTimer?.cancel();
    speech.stop();
    if (googleMapController != null) {
      googleMapController!.dispose();
    }
    super.onClose();
  }

  // --- LOCATION FILTER HELPERS ---
  final RxList<String> availableCountries = <String>[].obs;
  final RxList<String> availableCities = <String>[].obs;

  void _updateUniqueLocations() {
    final countries =
        placeController.places
            .map((p) => p.address.country.trim())
            .where((c) => c.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    availableCountries.assignAll(countries);
    _updateAvailableCities();
  }

  void _updateAvailableCities() {
    final country = searchFilters.value.selectedCountry;
    if (country == null || country.isEmpty || country.toLowerCase() == 'any') {
      final cities =
          placeController.places
              .map((p) => p.address.city.trim())
              .where((c) => c.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
      availableCities.assignAll(cities);
    } else {
      final cities =
          placeController.places
              .where(
                (p) =>
                    p.address.country.trim().toLowerCase() ==
                    country.toLowerCase(),
              )
              .map((p) => p.address.city.trim())
              .where((c) => c.isNotEmpty)
              .toSet()
              .toList()
            ..sort();
      availableCities.assignAll(cities);
    }
  }

  void setLocationFilter({String? country, String? city}) async {
    final currentFilters = searchFilters.value;

    // If country changed, city might need to be reset
    String? finalCity = city;
    if (country != currentFilters.selectedCountry) {
      finalCity = null;
    }

    searchFilters.value = currentFilters.copyWith(
      selectedCountry: country,
      selectedCity: finalCity,
      enableLocationFilter:
          (country != null && country.isNotEmpty) ||
          (finalCity != null && finalCity.isNotEmpty),
    );

    _updateAvailableCities();
    applyFilters();

    // Auto-navigate to the selected location
    if (finalCity != null && finalCity.isNotEmpty) {
      _navigateToSpecificLocation('$finalCity, ${country ?? ""}');
    } else if (country != null &&
        country.isNotEmpty &&
        country.toLowerCase() != 'any') {
      _navigateToSpecificLocation(country);
    }
  }

  Future<void> _navigateToSpecificLocation(String locationName) async {
    try {
      final suggestions = await GooglePlacesService.geocodeAddress(
        locationName,
      );
      if (suggestions.isNotEmpty && suggestions.first.location != null) {
        final target = suggestions.first.location!;
        final zoom = locationName.contains(',') ? 12.0 : 7.0;
        moveCameraToLatLng(target, zoom: zoom);
      }
    } catch (e) {
      AppLoggerHelper.warning('Could not navigate to $locationName: $e');
    }
  }
}
