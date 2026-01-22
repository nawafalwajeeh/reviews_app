// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/features/review/models/place_category_model.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/features/review/models/review_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/exceptions/format_exceptions.dart';
import 'package:reviews_app/utils/exceptions/platform_exceptions.dart';

import '../../../features/personalization/models/user_model.dart';
import '../../../utils/exceptions/firebase_exceptions.dart';
import 'place_batch_writer.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlaceRepository extends GetxController {
  static PlaceRepository get instance => Get.find();

  /// Variables
  final _db = FirebaseFirestore.instance;

  // get the current userId
  String get getCurrentUserId => AuthenticationRepository.instance.getUserID;

  /// -- Get Limited Featured Places
  Future<List<PlaceModel>> getFeaturedPlaces({int limit = 4}) async {
    try {
      final snapshot = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('IsFeatured', isEqualTo: true)
          .limit(limit)
          .get();
      return snapshot.docs.map((doc) => PlaceModel.fromSnapshot(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw 'Something went wrong. Please try again.';
    }
  }

  /// Returns a Stream that updates whenever the list of featured places changes.
  Stream<List<PlaceModel>> getFeaturedPlacesStream() {
    try {
      return _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('IsFeatured', isEqualTo: true)
          .snapshots() // Get the real-time stream
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => PlaceModel.fromSnapshot(doc))
                .toList();
          });
    } on FirebaseException catch (e) {
      // It's generally better to let the error propagate up the stream,
      // but here we wrap it for consistency if needed downstream.
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while streaming featured places.';
      throw txt.somethingWentWrong;
    }
  }

  /// Returns a Stream of the newest places, limited by count.
  Stream<List<PlaceModel>> getNewestPlacesStream({int limit = 10}) {
    try {
      return _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .orderBy('DateAdded', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => PlaceModel.fromSnapshot(doc))
                .toList();
          });
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Returns a Stream of trending places (Top Rated & Most Viewed)
  Stream<List<PlaceModel>> getTrendingPlacesStream({int limit = 10}) {
    try {
      return _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .orderBy('AverageRating', descending: true)
          .orderBy('ViewCount', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => PlaceModel.fromSnapshot(doc))
                .toList();
          });
    } on FirebaseException {
      // If composite index is missing, fallback to just AverageRating
      return _db
          .collection('Places')
          .orderBy('AverageRating', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => PlaceModel.fromSnapshot(doc))
                .toList();
          });
    }
  }

  /// Get All Places for Map (High limit, sorted by Rating)
  Future<List<PlaceModel>> fetchAllPlacesForMap() async {
    try {
      // Fetch a larger number of places for the map (e.g., 1000)
      // We sort by rating to ensure the "best" places definitely show up if we hit the limit.
      final snapshot = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .orderBy('AverageRating', descending: true)
          .limit(1000)
          .get();

      return snapshot.docs.map((doc) => PlaceModel.fromSnapshot(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Get places paginated - Enhanced with Server-Side Filtering (and Search)
  Future<({List<PlaceModel> places, DocumentSnapshot? lastDoc})>
  fetchPlacesPaginated({
    int limit = 10,
    DocumentSnapshot? startAfter,
    String? categoryId,
    String? query, // Added for search
    double? minRating,
    bool? isFeatured,
    bool? descending = true,
    String? country,
    String? city,
    String? creatorId,
  }) async {
    try {
      Query firestoreQuery = _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true);

      // 1. Filter by Category
      if (categoryId != null && categoryId.isNotEmpty) {
        firestoreQuery = firestoreQuery.where(
          'CategoryId',
          isEqualTo: categoryId,
        );
      }

      // 2. Filter by Featured status
      if (isFeatured == true) {
        firestoreQuery = firestoreQuery.where('IsFeatured', isEqualTo: true);
      }

      // Filter by Creator
      if (creatorId != null && creatorId.isNotEmpty) {
        firestoreQuery = firestoreQuery.where('UserId', isEqualTo: creatorId);
      }

      // Filter by Country
      if (country != null && country.isNotEmpty) {
        // Assuming Address is stored as a Map field 'Address'
        // and Country is a key within it.
        // If Address fields are flattened, adjust accordingly (e.g. 'Country').
        // Based on PascalCase convention:
        firestoreQuery = firestoreQuery.where(
          'Address.Country',
          isEqualTo: country,
        );
      }

      // Filter by City
      if (city != null && city.isNotEmpty) {
        firestoreQuery = firestoreQuery.where('Address.City', isEqualTo: city);
      }

      // 3. Filter by Min Rating
      if (minRating != null && minRating > 0) {
        firestoreQuery = firestoreQuery.where(
          'AverageRating',
          isGreaterThanOrEqualTo: minRating,
        );
      }

      // 5. Apply Search Filter if provided
      if (query != null && query.isNotEmpty) {
        firestoreQuery = firestoreQuery
            .where('Title', isGreaterThanOrEqualTo: query)
            .where('Title', isLessThan: '$query\uf8ff');
      }

      // 4. Apply Sorting
      // Note: Firestore requires the first orderBy field to match the first inequality filter.
      if (query != null && query.isNotEmpty) {
        // When searching by title prefix, we MUST order by Title first
        firestoreQuery = firestoreQuery.orderBy('Title', descending: false);
      } else if (minRating != null && minRating > 0) {
        firestoreQuery = firestoreQuery.orderBy(
          'AverageRating',
          descending: descending ?? true,
        );
        firestoreQuery = firestoreQuery.orderBy('DateAdded', descending: true);
      } else {
        firestoreQuery = firestoreQuery.orderBy(
          'DateAdded',
          descending: descending ?? true,
        );
      }

      if (startAfter != null) {
        firestoreQuery = firestoreQuery.startAfterDocument(startAfter);
      }

      final snapshot = await firestoreQuery.limit(limit).get();

      final places = snapshot.docs
          .map(
            (doc) => PlaceModel.fromSnapshot(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList();

      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (places: places, lastDoc: lastDoc);
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Get reviews for a place paginated
  Future<({List<ReviewModel> reviews, DocumentSnapshot? lastDoc})>
  fetchReviewsPaginated({
    required String placeId,
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      var query = _db
          .collection('Reviews')
          .where('placeId', isEqualTo: placeId)
          .orderBy('timestamp', descending: true);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.limit(limit).get();

      final reviews = snapshot.docs
          .map(
            (doc) => ReviewModel.fromSnapshot(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList();

      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (reviews: reviews, lastDoc: lastDoc);
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// -- Get Real-Time Stream of Places by Category
  /// Returns a Stream that updates whenever the places in the specified category change.
  /// This performs a two-step query using Firestore Streams.
  Stream<List<PlaceModel>> getPlacesForCategoryStream(String categoryId) {
    try {
      // 1. Get a stream of the PlaceCategory links for the given categoryId
      final placeCategoryStream = _db
          .collection('PlaceCategory')
          .where('categoryId', isEqualTo: categoryId)
          .snapshots();

      // 2. Map the stream of PlaceCategory snapshots to a stream of PlaceModels.
      return placeCategoryStream.asyncMap((placeCategoryQuery) async {
        // Extract placeIds from the PlaceCategory documents
        final placeIds = placeCategoryQuery.docs
            .map((doc) => PlaceCategoryModel.fromSnapshot(doc).placeId)
            .toList();

        // CRITICAL FIX: Firestore 'whereIn' fails on empty lists.
        if (placeIds.isEmpty) {
          return <PlaceModel>[];
        }

        // 3. Query the 'Places' collection using the extracted IDs
        // Note: Firestore 'whereIn' is limited to 10 items. Consider splitting
        // the list and merging results for production if you expect more than 10.
        final placesQuery = await _db
            .collection('Places')
            .where('IsVisibleToUsers', isEqualTo: true)
            .where(
              'Id',
              whereIn: placeIds,
            ) // Assumes 'Id' field matches doc ID or PlaceModel.id
            .get();

        // 4. Convert QuerySnapshot to List<PlaceModel>
        return placesQuery.docs
            .map((doc) => PlaceModel.fromSnapshot(doc))
            .toList();
      });
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while streaming places by category.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Get All Featured Places
  Future<List<PlaceModel>> getAllFeaturedPlaces() async {
    try {
      final snapshot = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('IsFeatured', isEqualTo: true)
          .get();
      return snapshot.docs
          .map((querySnapshot) => PlaceModel.fromSnapshot(querySnapshot))
          .toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Get Places by Category
  Future<List<PlaceModel>> getPlacesByCategory(String categoryId) async {
    try {
      final snapshot = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('CategoryId', isEqualTo: categoryId)
          .get();
      return snapshot.docs
          .map((querySnapshot) => PlaceModel.fromSnapshot(querySnapshot))
          .toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Get Places based on the Query
  Future<List<PlaceModel>> fetchPlacesByQuery(Query query) async {
    try {
      final querySnapshot = await query.get();
      final List<PlaceModel> placeList = querySnapshot.docs
          .map((doc) => PlaceModel.fromQuerySnapshot(doc))
          .toList();
      return placeList;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again';
      throw txt.somethingWentWrong;
    }
  }

  /// Server-side search for places by Title
  Future<List<PlaceModel>> searchPlacesServerSide(
    String query, {
    String? categoryId,
  }) async {
    try {
      if (query.isEmpty) return [];

      // Note: Firestore queries are case-sensitive.
      // This assumes titles are stored slightly normalized or user types correct case.
      // A common simple improvement is to convert query to Title Case if titles are Title Case.
      // For now, we perform a standard prefix search.

      Query firestoreQuery = _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true);

      if (categoryId != null && categoryId.isNotEmpty) {
        firestoreQuery = firestoreQuery.where(
          'CategoryId',
          isEqualTo: categoryId,
        );
      }

      final snapshot = await firestoreQuery
          .where('Title', isGreaterThanOrEqualTo: query)
          .where('Title', isLessThan: '$query\uf8ff')
          .limit(20) // Limit results for performance
          .get();

      return snapshot.docs
          .map(
            (doc) => PlaceModel.fromSnapshot(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Get Places by Viewport Bounds (Geo-Search)
  /// Retrieves places within a specific Latitude range from Server,
  /// then filters by Longitude client-side.
  Future<List<PlaceModel>> fetchPlacesInBounds({
    required double minLat,
    required double maxLat,
    required double minLng,
    required double maxLng,
  }) async {
    try {
      // 1. Server-side: Filter by Latitude (Range query)
      // Firestore allows range filters on only one field per query.
      final snapshot = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('Latitude', isGreaterThanOrEqualTo: minLat)
          .where('Latitude', isLessThanOrEqualTo: maxLat)
          .limit(500) // Safety limit per viewport load
          .get();

      // 2. Client-side: Filter by Longitude and map to models
      return snapshot.docs.map((doc) => PlaceModel.fromSnapshot(doc)).where((
        place,
      ) {
        return place.longitude >= minLng && place.longitude <= maxLng;
      }).toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      AppLoggerHelper.error('Error fetching bounds: $e');
      return [];
    }
  }

  /// -- Get Favorite Places based on a list of place IDs.
  Future<List<PlaceModel>> getFavoritePlaces(List<String> placeIds) async {
    try {
      final snapshot = await _db
          .collection('Places')
          .where(FieldPath.documentId, whereIn: placeIds)
          .get();

      return snapshot.docs
          .map((querySnapshot) => PlaceModel.fromSnapshot(querySnapshot))
          .toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Fetches places for a specific category.
  /// If the limit is -1, retrieves all places for the category;
  ///  otherwise, limits the result based on the provided limit.
  /// Returns a list of [PlaceModel] objects.
  Future<List<PlaceModel>> getPlacesForCategory(
    String categoryId, {
    int limit = 4,
  }) async {
    try {
      // 1. Query to get all documnets where placeId matches the provided categoryId & Fetch
      // limited or unlimited based on the limit parameter
      QuerySnapshot placeCategoryQuery = limit == -1
          ? await _db
                .collection('PlaceCategory')
                .where('categoryId', isEqualTo: categoryId)
                .get()
          : await _db
                .collection('PlaceCategory')
                .where('categoryId', isEqualTo: categoryId)
                .limit(limit)
                .get();

      // 2. Extract placeIds from the documents
      final placeIds = placeCategoryQuery.docs
          .map((doc) => PlaceCategoryModel.fromSnapshot(doc).placeId)
          .toList();

      // --- CRITICAL FIX: Prevent invalid `whereIn` query ---
      // If placeIds is empty, the subsequent Firebase query will fail and throw an exception.
      // We return an empty list immediately to signal 'No Data Found' successfully.
      if (placeIds.isEmpty) return [];

      // 3. Query to get all documents where the placeId is in the list of placeIds
      final placesQuery = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('Id', whereIn: placeIds)
          .get();

      // 4. Extract relevant data from the documents

      // 4. Extract relevant data from the documents
      List<PlaceModel> places = placesQuery.docs
          .map((doc) => PlaceModel.fromSnapshot(doc))
          .toList();

      return places;
    } on FirebaseException catch (e) {
      // Re-throw the message to be handled by the FutureBuilder's snapshot.hasError
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// not for changes within the *Place document* itself (e.g., a rating update).
  Stream<List<PlaceModel>> streamPlacesForCategory({
    required String categoryId,
  }) {
    // 1. Stream PlaceCategory documents to get the list of place IDs.
    return _db
        .collection('PlaceCategory')
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .asyncMap((placeCategoryQuery) async {
          // 2. Extract placeIds from the documents
          final placeIds = placeCategoryQuery.docs
              .map((doc) => PlaceCategoryModel.fromSnapshot(doc).placeId)
              .toList();

          // 3. Use the strongly-typed, chunking helper to fetch the Places.
          // The result (Future<List<PlaceModel>>) is awaited by asyncMap,
          // which resolves the final Stream element type to List<PlaceModel>.
          return await _fetchPlacesByIds(placeIds);
        })
        .handleError((error) {
          // Handle errors specific to the stream operation
          if (error is FirebaseException) {
            throw AppFirebaseException(error.code).message;
          } else if (error is PlatformException) {
            throw AppPlatformException(error.code).message;
          }
          // throw 'Something went wrong streaming category places: $error';
          throw txt.somethingWentWrong;
        });
  }

  /// -- Get Real-Time Stream of Place Count for a Category
  Stream<int> getCategoryPlaceCountStream(String categoryId) {
    return _db
        .collection('PlaceCategory')
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) => snapshot.docs.length)
        .handleError((e) {
          AppLoggerHelper.error('Error streaming category count: $e');
          return 0;
        });
  }

  /// -- Get Total Place Count in Database
  Future<int> getTotalPlaceCount({String? categoryId}) async {
    try {
      Query query = _db.collection('Places');
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.where('CategoryId', isEqualTo: categoryId);
      }
      final aggregateQuery = await query.count().get();
      return aggregateQuery.count ?? 0;
    } catch (e) {
      AppLoggerHelper.error('Error getting total place count: $e');
      return 0;
    }
  }

  /// to respect the Firestore limit of 10 items in a 'whereIn' clause.
  Future<List<PlaceModel>> _fetchPlacesByIds(List<String> placeIds) async {
    if (placeIds.isEmpty) return const [];

    List<PlaceModel> allPlaces = [];
    const chunkSize = 10;

    for (int i = 0; i < placeIds.length; i += chunkSize) {
      final chunk = placeIds.sublist(
        i,
        i + chunkSize > placeIds.length ? placeIds.length : i + chunkSize,
      );

      // Use .get() (Future) for fetching, as this is used inside asyncMap
      // and guarantees a single, strongly-typed result (List<PlaceModel>).
      final placesQuery = await _db
          .collection('Places')
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('Id', whereIn: chunk)
          .get();

      allPlaces.addAll(
        placesQuery.docs.map((doc) => PlaceModel.fromSnapshot(doc)).toList(),
      );
    }

    return allPlaces;
  }

  /// Required for Details Screen: Stream a single Place document for real-time updates
  Stream<PlaceModel> streamSinglePlace(String placeId) {
    return _db
        .collection('Places')
        .doc(placeId)
        .snapshots()
        .map((snapshot) => PlaceModel.fromSnapshot(snapshot))
        .handleError((e) {
          if (e is FirebaseException) {
            throw AppFirebaseException(e.code).message;
          }
          // throw 'Error streaming single place: $e';
          throw txt.somethingWentWrong;
        });
  }

  /// -- Create new place
  Future<String> createPlace(PlaceModel place) async {
    String placeId = place.id.isNotEmpty ? place.id : '';

    try {
      if (placeId.isNotEmpty) {
        // If ID is already provided (e.g. UUID from controller), use it
        await _db.collection('Places').doc(placeId).set(place.toJson());
      } else {
        // Otherwise let Firestore generate one
        final data = await _db.collection('Places').add(place.toJson());
        placeId = data.id;
      }

      // Update the place model with the generated ID for batch use
      final placeWithId = place.copyWith(id: placeId);

      // Instantiate the batch writer, which initializes the WriteBatch internally
      final batchWriter = PlaceBatchWriter(db: _db);

      // Call the writer's methods to add operations to the internal batch.
      // if (placeWithId.images != null && placeWithId.images!.isNotEmpty) {
      //   batchWriter.addImagesToGallery(placeWithId);

      //   await batchWriter.updateCollection(placeWithId);
      // }
      if (placeWithId.thumbnail.isNotEmpty) {
        batchWriter.addImagesToGallery(placeWithId);
        await batchWriter.updateCollection(placeWithId);
      }

      // 4. Commit the internal batch atomically.
      await batchWriter.commit();

      // return data.id;
      return placeId;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    } finally {}
  }

  /// -- Create new Place Category
  Future<String> createPlaceCategory(PlaceCategoryModel placeCategory) async {
    try {
      final data = await _db
          .collection('PlaceCategory')
          .add(placeCategory.toJson());
      return data.id;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Update place.
  Future<void> updatePlace(PlaceModel place) async {
    try {
      // await _db.collection('Places').doc(place.id).update(place.toJson());
      final batchWriter = PlaceBatchWriter(db: _db);
      await batchWriter.updatePlace(place);
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Update Place Instance
  Future<void> updatePlaceSpecificValue(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      await _db.collection('Places').doc(id).update(data);
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Get Places Categories
  Future<List<PlaceCategoryModel>> getPlaceCategories(String placeId) async {
    try {
      final snapshot = await _db
          .collection('PlaceCategory')
          .where('placeId', isEqualTo: placeId)
          .get();
      return snapshot.docs
          .map(
            (querySnapshot) => PlaceCategoryModel.fromSnapshot(querySnapshot),
          )
          .toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Remove Place category
  Future<void> removePlaceCategory(String placeId, String categoryId) async {
    try {
      final result = await _db
          .collection('PlaceCategory')
          .where('placeId', isEqualTo: placeId)
          .get();
      for (final doc in result.docs) {
        await doc.reference.delete();
      }
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Delete Place
  Future<void> deletePlace(PlaceModel place) async {
    try {
      debugPrint('🗑️  Deleting place: ${place.title}');

      final placeId = place.id;

      // Create batch for atomic deletion
      final batch = _db.batch();
      final placeRef = _db.collection('Places').doc(placeId);

      // Calculate total images to delete (for updating PhotoCount)
      int totalImagesToDelete = 0;
      if (place.thumbnail.isNotEmpty) totalImagesToDelete++;
      if (place.images != null) totalImagesToDelete += place.images!.length;

      // 1. Delete main place
      batch.delete(placeRef);

      // 2. Delete GalleryImages
      final galleryImages = await _db
          .collection('GalleryImages')
          .where('PlaceId', isEqualTo: placeId)
          .get();

      for (var doc in galleryImages.docs) {
        batch.delete(doc.reference);
      }

      // 3. Delete PlaceCategory links
      final placeCategories = await _db
          .collection('PlaceCategory')
          .where('placeId', isEqualTo: placeId)
          .get();

      for (var doc in placeCategories.docs) {
        batch.delete(doc.reference);
      }

      // 4. Update Collections - Decrement PhotoCount
      if (totalImagesToDelete > 0) {
        final collectionDocRef = _db
            .collection('Collections')
            .doc(place.categoryId);

        // Use FieldValue.increment with negative value to decrement
        batch.update(collectionDocRef, {
          'PhotoCount': FieldValue.increment(-totalImagesToDelete),
          'LastUpdated': FieldValue.serverTimestamp(),
        });
      }

      // 5. Delete Reviews
      final reviews = await _db
          .collection('Reviews')
          .where('placeId', isEqualTo: placeId)
          .get();
      for (var doc in reviews.docs) {
        batch.delete(doc.reference);
      }

      // 6. Delete Comments
      final comments = await _db
          .collection('Comments')
          .where('placeId', isEqualTo: placeId)
          .get();
      for (var doc in comments.docs) {
        batch.delete(doc.reference);
      }

      // 7. Delete Likes Subcollection
      final likes = await _db
          .collection('Places')
          .doc(placeId)
          .collection('Likes')
          .get();
      for (var doc in likes.docs) {
        batch.delete(doc.reference);
      }

      // 8. Delete Viewa Subcollection
      final views = await _db
          .collection('Places')
          .doc(placeId)
          .collection('Views')
          .get();
      for (var doc in views.docs) {
        batch.delete(doc.reference);
      }

      // Execute all at once
      await batch.commit();

      // 9. Delete Supabase storage files (images and videos)
      try {
        final storage = Supabase.instance.client.storage;
        final userId = place.userId;

        // Helper to delete folder contents
        Future<void> deleteFolder(String bucket, String prefix) async {
          try {
            final List<FileObject> objects = await storage
                .from(bucket)
                .list(path: prefix);
            if (objects.isNotEmpty) {
              final paths = objects.map((e) => '$prefix/${e.name}').toList();
              await storage.from(bucket).remove(paths);
            }
          } catch (e) {
            AppLoggerHelper.error('Error cleaning storage $prefix: $e');
          }
        }

        // Delete place images and videos
        await deleteFolder('Images', 'Places/Images/$userId/$placeId');
        await deleteFolder('Images', 'Places/Videos/$userId/$placeId');
      } catch (e) {
        AppLoggerHelper.error('Error deleting place storage files: $e');
        // Don't block place deletion for storage errors
      }

      debugPrint('✅ Deleted place ${place.title} from all collections');
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Decrements the total review count and the count for the specific rating
  /// within the RatingDistribution map when a review is **deleted**.
  /// The rating is expected to be a whole number (1-5).
  Future<void> removeReviewRating(String placeId, int ratingToRemove) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);
      final starKey = ratingToRemove.toString();

      // Basic input validation: ensure rating is within 1-5 range.
      if (ratingToRemove < 1 || ratingToRemove > 5) return;

      // Use Firestore's atomic increment feature with a negative value (-1)
      await placeRef.update({
        // 1. Decrement the total number of reviews
        'ReviewCount': FieldValue.increment(-1),
        // 2. Decrement the count for this specific star rating in the Map
        'RatingDistribution.$starKey': FieldValue.increment(-1),
      });
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while removing review rating. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Handles the change in rating when a user **edits** an existing review.
  /// It decrements the old rating's count and increments the new rating's count
  /// in the RatingDistribution map.
  ///
  /// The overall ReviewCount is NOT modified since the review still exists.
  Future<void> updateRatingChange({
    required String placeId,
    required int oldRating,
    required int newRating,
  }) async {
    // Optimization: If the ratings are the same, no database update is necessary.
    if (oldRating == newRating) return;

    try {
      final placeRef = _db.collection('Places').doc(placeId);
      final oldStarKey = oldRating.toString();
      final newStarKey = newRating.toString();

      // Basic input validation: ensure both ratings are within 1-5 range.
      if (oldRating < 1 || oldRating > 5 || newRating < 1 || newRating > 5) {
        return;
      }

      await placeRef.update({
        // 1. Decrement the count of the old rating
        'RatingDistribution.$oldStarKey': FieldValue.increment(-1),
        // 2. Increment the count of the new rating
        'RatingDistribution.$newStarKey': FieldValue.increment(1),
        // Note: ReviewCount is deliberately unchanged here.
      });
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while updating review rating change. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Updates the total review count and calculates the new average rating for a place.
  Future<void> updatePlaceRatingStatistics(
    String placeId,
    double newRating,
  ) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);

      // 1. Determine the star key (1-5) for the distribution map.
      // We round the newRating to the nearest whole number to use as the distribution key.
      final starKey = newRating.round().toString();

      // Guard: Ensure the star key is valid (1, 2, 3, 4, 5)
      if (!['1', '2', '3', '4', '5'].contains(starKey)) {
        // Log this issue if it happens, but shouldn't for typical 1-5 star systems.
        throw Exception(
          'Invalid rating value ($newRating) received for distribution update.',
        );
      }

      // 2. Use Firestore's atomic increment feature for both the total count
      // and the specific star rating count inside the RatingDistribution map.
      await placeRef.update({
        'ReviewCount': FieldValue.increment(1),
        // This syntax uses dot notation to atomically increment a value inside a Map field.
        'RatingDistribution.$starKey': FieldValue.increment(1),
      });

      // 3. IMPORTANT: We no longer need to calculate and update 'AverageRating'
      // because the PlaceModel recalculates the average from the RatingDistribution
      // every time it reads the document.
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while updating place rating. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// -- Get Single Place by ID
  Future<PlaceModel?> getPlaceById(String placeId) async {
    try {
      debugPrint('🔍 PlaceRepository: Fetching place with ID: "$placeId"');
      final documentSnapshot = await _db
          .collection('Places')
          .doc(placeId)
          .get();

      if (documentSnapshot.exists) {
        return PlaceModel.fromSnapshot(documentSnapshot);
      } else {
        debugPrint('⚠️ PlaceRepository: Document $placeId does not exist.');
      }
      return null;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Failed to fetch place: $e';
      throw txt.somethingWentWrong;
    }
  }

  /// Update category link silently
  Future<void> updatePlaceCategory(
    String placeId,
    String oldCategoryId,
    String newCategoryId,
  ) async {
    try {
      // Get place to calculate image count
      final place = await getPlaceById(placeId);
      if (place == null) return;

      // Calculate image count
      int imageCount = 0;
      if (place.thumbnail.isNotEmpty) imageCount++;
      if (place.images != null) imageCount += place.images!.length;

      // 1. Remove old link
      final oldLinks = await _db
          .collection('PlaceCategory')
          .where('placeId', isEqualTo: placeId)
          .where('categoryId', isEqualTo: oldCategoryId)
          .get();

      for (var doc in oldLinks.docs) {
        await doc.reference.delete();
      }

      // 2. Create new link
      await _db.collection('PlaceCategory').add({
        'placeId': placeId,
        'categoryId': newCategoryId,
      });

      // 3. Update Collections - Decrement old, increment new
      if (imageCount > 0) {
        // Decrement old category
        await _decrementCollectionPhotoCount(oldCategoryId, imageCount);

        // Increment new category
        await _incrementCollectionPhotoCount(newCategoryId, imageCount);
      }
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Firestore path to the current user's like document for a specific place.
  DocumentReference _getUserLikeDocRef(String placeId, String userId) {
    return _db
        .collection('Places')
        .doc(placeId)
        .collection('Likes')
        .doc(userId);
  }

  /// Toggles the like status and updates the count using a transaction.

  /// [isLiking] is true if the user is performing a LIKE action, false for UNLIKE.

  Future<void> togglePlaceLikeStatus(
    String placeId,
    String userId,
    bool isLiking,
  ) async {
    final likeDocRef = _getUserLikeDocRef(placeId, userId);

    final placeDocRef = _db.collection('Places').doc(placeId);

    try {
      await _db.runTransaction((transaction) async {
        // 1. Update the Like subcollection

        if (isLiking) {
          // User is liking the place, create the like document

          transaction.set(likeDocRef, {
            'UserId': userId,
            'timestamp': FieldValue.serverTimestamp(),
          });

          // 2. Update the likeCount on the main Place document

          transaction.update(placeDocRef, {
            'LikeCount': FieldValue.increment(1),
          });
        } else {
          // User is unliking the place, delete the like document

          transaction.delete(likeDocRef);

          // 2. Update the likeCount on the main Place document

          transaction.update(placeDocRef, {
            'LikeCount': FieldValue.increment(-1),
          });
        }
      });
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while updating like status. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Gets a stream of the current user's like status for a place.

  Stream<bool> getPlaceLikeStatusStream(String placeId, String userId) {
    return _getUserLikeDocRef(
      placeId,
      userId,
    ).snapshots().map((snapshot) => snapshot.exists);
  }

  /// Gets a stream of the total like count for a place.

  Stream<int> getPlaceLikeCountStream(String placeId) {
    return _db.collection('Places').doc(placeId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return (snapshot.data()!['LikeCount'] as int? ?? 0);
      }

      return 0;
    });
  }

  Future<void> debugRepositoryMethod(String placeId) async {
    try {
      debugPrint('🔧 Debugging repository method...');

      // Test if we can access Firestore directly
      final docRef = _db.collection('Places').doc(placeId);

      debugPrint('📄 Document path: ${docRef.path}');

      final document = await docRef.get();
      debugPrint('📊 Document exists: ${document.exists}');

      if (document.exists) {
        final data = document.data();
        debugPrint('📋 Document data: $data');

        if (data != null) {
          debugPrint('🏷️ Place title from direct query: ${data['title']}');
        }
      } else {
        debugPrint('❌ Document does not exist in Firestore');

        // List available places to see what's there
        final querySnapshot = await _db.collection('Places').limit(5).get();
        debugPrint('📊 Available places in database:');
        for (final doc in querySnapshot.docs) {
          debugPrint('   - ${doc.id}: ${doc.data()['title']}');
        }
      }
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong while updating like status. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  Future<PlaceModel> fetchPlaceByIdDirect(String placeId) async {
    try {
      debugPrint('🚀 Using direct Firestore approach...');

      final document = await _db.collection('Places').doc(placeId).get();

      if (document.exists) {
        final data = document.data();
        if (data != null) {
          // Create PlaceModel manually to avoid repository issues
          return PlaceModel(
            id: document.id,
            title: data['Title']?.toString() ?? 'Unknown',
            description: data['Description']?.toString() ?? '',
            address: data['Address'], // You might need to handle this
            categoryId: data['CategoryId']?.toString() ?? '',
            averageRating: data['AverageRating'],
            userId: data['UserId'],
            thumbnail: data['Thumbnail'],
          );
        }
      }
      // throw Exception('Place not found');
      throw Exception(txt.noPlacesFound);
    } catch (e) {
      debugPrint('💥 Direct approach error: $e');
      rethrow;
    }
  }

  /// -- Data Repair (Run once to fix corrupted data)
  Future<void> repairData() async {
    try {
      debugPrint('🔧 Starting Data Repair...');

      // 1. Fetch ALL places
      final placesSnapshot = await _db.collection('Places').get();
      final places = placesSnapshot.docs
          .map((doc) => PlaceModel.fromSnapshot(doc))
          .toList();

      debugPrint('Found ${places.length} places to check.');

      final batch = _db.batch();
      int operationCount = 0;

      for (var place in places) {
        bool needsUpdate = false;

        // A. Fix isFeatured (Force to true)
        if (place.isFeatured != true) {
          debugPrint('Fixing isFeatured for ${place.title}');
          batch.update(_db.collection('Places').doc(place.id), {
            'IsFeatured': true,
          });
          operationCount++;
          needsUpdate = true;
        }

        // B. Fix PlaceCategory Link
        final categoryQuery = await _db
            .collection('PlaceCategory')
            .where('placeId', isEqualTo: place.id)
            .where('categoryId', isEqualTo: place.categoryId)
            .get();

        if (categoryQuery.docs.isEmpty) {
          debugPrint(
            'Restoring missing Category Link for ${place.title} (Cat: ${place.categoryId})',
          );
          final newLinkRef = _db.collection('PlaceCategory').doc();
          batch.set(newLinkRef, {
            'placeId': place.id,
            'categoryId': place.categoryId,
          });
          operationCount++;
          needsUpdate = true;
        }
      }

      if (operationCount > 0) {
        await batch.commit();
        debugPrint('✅ Data Repair Complete: Performed $operationCount fixes.');
      } else {
        debugPrint('✅ Data Repair Complete: No issues found.');
      }
    } catch (e) {
      debugPrint('❌ Data Repair Failed: $e');
    }
  }

  /// -- Repair PhotoCount in Collections
  Future<void> repairCollectionPhotoCounts() async {
    try {
      debugPrint('🔧 Starting Collection PhotoCount repair...');

      // Get all collections
      final collectionsSnapshot = await _db.collection('Collections').get();

      for (var collectionDoc in collectionsSnapshot.docs) {
        final collectionId = collectionDoc.id;

        // Count actual GalleryImages for this collection
        final galleryImagesQuery = await _db
            .collection('GalleryImages')
            .where('CollectionId', isEqualTo: collectionId)
            .get();

        final actualCount = galleryImagesQuery.docs.length;
        final currentCount = collectionDoc.data()['PhotoCount'] as int? ?? 0;

        if (actualCount != currentCount) {
          debugPrint(
            'Fixing Collection $collectionId: $currentCount → $actualCount',
          );

          await collectionDoc.reference.update({
            'PhotoCount': actualCount,
            'LastUpdated': FieldValue.serverTimestamp(),
          });
        }
      }

      debugPrint('✅ Collection PhotoCount repair complete');
    } catch (e) {
      debugPrint('❌ Repair failed: $e');
    }
  }

  /// Decrement PhotoCount when images are removed
  Future<void> _decrementCollectionPhotoCount(
    String categoryId,
    int countToRemove,
  ) async {
    if (countToRemove <= 0 || categoryId.isEmpty) return;

    try {
      final collectionDocRef = _db.collection('Collections').doc(categoryId);
      await collectionDocRef.update({
        'PhotoCount': FieldValue.increment(-countToRemove),
        'LastUpdated': FieldValue.serverTimestamp(),
      });
      debugPrint('📉 Decremented $countToRemove from Collection $categoryId');
    } catch (e) {
      debugPrint('Error decrementing collection count: $e');
      rethrow;
    }
  }

  /// Increment PhotoCount when images are added
  Future<void> _incrementCollectionPhotoCount(
    String categoryId,
    int countToAdd,
  ) async {
    if (countToAdd <= 0 || categoryId.isEmpty) return;

    try {
      final collectionDocRef = _db.collection('Collections').doc(categoryId);
      await collectionDocRef.update({
        'PhotoCount': FieldValue.increment(countToAdd),
        'LastUpdated': FieldValue.serverTimestamp(),
      });
      debugPrint('📈 Incremented $countToAdd to Collection $categoryId');
    } catch (e) {
      debugPrint('Error incrementing collection count: $e');
      rethrow;
    }
  }

  // Public methods for external use if needed
  Future<void> decrementCollectionPhotoCount(
    String categoryId,
    int countToRemove,
  ) async {
    return _decrementCollectionPhotoCount(categoryId, countToRemove);
  }

  Future<void> incrementCollectionPhotoCount(
    String categoryId,
    int countToAdd,
  ) async {
    return _incrementCollectionPhotoCount(categoryId, countToAdd);
  }

  /// -- Increment view count for a place
  Future<void> incrementViewCount(String placeId) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);

      // Use atomic increment to avoid race conditions
      await placeRef.update({'ViewCount': FieldValue.increment(1)});

      debugPrint('👁️ Incremented view count for place: $placeId');
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      debugPrint('Error incrementing view count: $e');
      // Don't throw error for view count updates - it's not critical
    }
  }

  /// -- Get stream of view count for a place
  Stream<int> getPlaceViewCountStream(String placeId) {
    return _db.collection('Places').doc(placeId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return (snapshot.data()!['ViewCount'] as int? ?? 0);
      }
      return 0;
    });
  }

  /// -- Get total views for a creator (sum of all their places' views)
  Future<int> getCreatorTotalViews(String creatorUserId) async {
    try {
      final snapshot = await _db
          .collection('Places')
          .where('UserId', isEqualTo: creatorUserId)
          .get();

      int totalViews = 0;
      for (var doc in snapshot.docs) {
        totalViews += (doc.data()['ViewCount'] as int? ?? 0);
      }

      return totalViews;
    } catch (e) {
      debugPrint('Error getting creator total views: $e');
      return 0;
    }
  }

  /// -- Get most viewed places
  Future<List<PlaceModel>> getMostViewedPlaces({int limit = 10}) async {
    try {
      final snapshot = await _db
          .collection('Places')
          .orderBy('ViewCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => PlaceModel.fromSnapshot(doc)).toList();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  // Run this once in a separate script or admin panel
  Future<void> migrateAddViewCount() async {
    try {
      // Get all places
      final placesSnapshot = await _db.collection('Places').get();

      for (var doc in placesSnapshot.docs) {
        final data = doc.data();

        // Check if ViewCount field exists
        if (!data.containsKey('ViewCount')) {
          // Add ViewCount with default value 0
          await doc.reference.update({'ViewCount': 0});
          print('Added ViewCount to ${doc.id}');
        }
      }

      print('✅ Migration completed successfully');
    } catch (e) {
      print('❌ Migration failed: $e');
    }
  }

  Future<bool> recordUserView(String placeId, String userId) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);
      final viewDocRef = placeRef.collection('Views').doc(userId);

      return await _db.runTransaction((transaction) async {
        final docSnapshot = await transaction.get(viewDocRef);

        if (!docSnapshot.exists) {
          // جلب بيانات المستخدم داخل الـ transaction لضمان الدقة
          final userDoc = await transaction.get(
            _db.collection('Users').doc(userId),
          );
          final userData = userDoc.data();

          final viewData = {
            'userId': userId,
            'userName':
                '${userData?['FirstName'] ?? ''} ${userData?['LastName'] ?? ''}',
            'userAvatar': userData?['ProfilePicture'] ?? '',
            'timestamp': FieldValue.serverTimestamp(),
          };

          // تنفيذ العمليات
          transaction.set(viewDocRef, viewData);
          transaction.update(placeRef, {'ViewCount': FieldValue.increment(1)});

          return true; // مشاهدة جديدة
        }
        return false; // مشاهدة مكررة
      });
    } catch (e) {
      debugPrint('Error: $e');
      return false;
    }
  }

  /// Get users who liked a specific place
  Stream<List<UserModel>> getUsersWhoLikedPlace(String placeId) {
    return _db
        .collection('Places')
        .doc(placeId)
        .collection('Likes')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          final users = <UserModel>[];

          for (var likeDoc in snapshot.docs) {
            final userId = likeDoc.data()['userId'];
            if (userId != null) {
              try {
                final userDoc = await _db.collection('Users').doc(userId).get();
                if (userDoc.exists) {
                  users.add(UserModel.fromSnapshot(userDoc));
                }
              } catch (e) {
                debugPrint('Error fetching user $userId: $e');
              }
            }
          }

          return users;
        });
  }

  /// Get users who viewed a specific place (Paginated)
  Future<({List<String> userIds, DocumentSnapshot? lastDoc})>
  fetchPlaceViewersPaginated(
    String placeId, {
    int limit = 15,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _db
          .collection('Places')
          .doc(placeId)
          .collection('Views')
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      final userIds = snapshot.docs.map((doc) => doc.id).toList();
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (userIds: userIds, lastDoc: lastDoc);
    } catch (e) {
      debugPrint('Error fetching place viewers: $e');
      return (userIds: <String>[], lastDoc: null);
    }
  }

  /// Get users who viewed a specific place
  Stream<List<UserModel>> getUsersWhoViewedPlace(String placeId) {
    return _db
        .collection('Places')
        .doc(placeId)
        .collection('Views')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
          final users = <UserModel>[];

          for (var viewDoc in snapshot.docs) {
            final userId = viewDoc.data()['userId'];
            if (userId != null) {
              try {
                final userDoc = await _db.collection('Users').doc(userId).get();
                if (userDoc.exists) {
                  users.add(UserModel.fromSnapshot(userDoc));
                }
              } catch (e) {
                debugPrint('Error fetching user $userId: $e');
              }
            }
          }

          return users;
        });
  }

  /// Update like document with user info (modify your existing toggle method)
  Future<void> togglePlaceLikeStatusWithUserInfo(
    String placeId,
    String userId,
    bool isLiking,
  ) async {
    final likeDocRef = _db
        .collection('Places')
        .doc(placeId)
        .collection('Likes')
        .doc(userId);
    final now = DateTime.now();
    final placeDocRef = _db.collection('Places').doc(placeId);

    try {
      await _db.runTransaction((transaction) async {
        final likeDocSnapshot = await transaction.get(likeDocRef);

        if (isLiking && !likeDocSnapshot.exists) {
          // Get user info
          final userDoc = await transaction.get(
            _db.collection('Users').doc(userId),
          );
          final userData = userDoc.data();

          // Create like document with user info
          transaction.set(likeDocRef, {
            'userId': userId,
            // 'userName': (userData?['FirstName'] ?? '') +' ' +(userData?['LastName'] ?? ''),
            'userName':
                '${(userData?['FirstName'] ?? '')} ${(userData?['LastName'] ?? '')}',
            'userAvatar': userData?['ProfilePicture'] ?? '',
            'timestamp': FieldValue.serverTimestamp(),
            // 'formattedTime': _formatTimestamp(now),
            'formattedTime': txt.formatTimestamp(now),
          });

          // Update like count
          transaction.update(placeDocRef, {
            'LikeCount': FieldValue.increment(1),
          });
        } else if (!isLiking && likeDocSnapshot.exists) {
          // Remove like
          transaction.delete(likeDocRef);
          transaction.update(placeDocRef, {
            'LikeCount': FieldValue.increment(-1),
          });
        }
      });
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// -- Increment review count for a place (e.g. when a reply is added)
  Future<void> incrementReviewCount(String placeId) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);
      await placeRef.update({'ReviewCount': FieldValue.increment(1)});
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      debugPrint('Error incrementing review count: $e');
    }
  }

  /// -- Decrement review count for a place (e.g. when a reply is deleted)
  Future<void> decrementReviewCount(String placeId) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);
      await placeRef.update({'ReviewCount': FieldValue.increment(-1)});
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      debugPrint('Error decrementing review count: $e');
    }
  }

  //  Future<void> migrateAddTimestampsToInteractions() async {
  //   try {
  //     final db = FirebaseFirestore.instance;

  //     // Get all places
  //     final placesSnapshot = await db.collection('Places').get();

  //     for (final placeDoc in placesSnapshot.docs) {
  //       final placeId = placeDoc.id;

  //       // Process likes
  //       final likesSnapshot = await db
  //           .collection('Places')
  //           .doc(placeId)
  //           .collection('Likes')
  //           .get();

  //       for (final likeDoc in likesSnapshot.docs) {
  //         final data = likeDoc.data();
  //         if (!data.containsKey('timestamp')) {
  //           await likeDoc.reference.update({
  //             'timestamp': FieldValue.serverTimestamp(),
  //             'formattedTime': _formatTimestamp(DateTime.now()),
  //           });
  //         }
  //       }

  //       // Process views (if they exist)
  //       final viewsSnapshot = await db
  //           .collection('Places')
  //           .doc(placeId)
  //           .collection('Views')
  //           .get();

  //       for (final viewDoc in viewsSnapshot.docs) {
  //         final data = viewDoc.data();
  //         if (!data.containsKey('timestamp')) {
  //           await viewDoc.reference.update({
  //             'timestamp': FieldValue.serverTimestamp(),
  //             'formattedTime': _formatTimestamp(DateTime.now()),
  //           });
  //         }
  //       }

  //       debugPrint('Updated timestamps for place $placeId');
  //     }

  //     debugPrint('✅ Timestamp migration completed');
  //   } catch (e) {
  //     debugPrint('❌ Timestamp migration failed: $e');
  //   }
  // }
  Future<void> migrateAndFixViewCounts() async {
    try {
      final db = FirebaseFirestore.instance;

      debugPrint('🔄 Starting view count migration...');

      // Get all places
      final placesSnapshot = await db.collection('Places').get();

      debugPrint('📊 Found ${placesSnapshot.docs.length} places to check');

      for (final placeDoc in placesSnapshot.docs) {
        final placeId = placeDoc.id;
        final placeData = placeDoc.data();

        // Get actual count from Views subcollection
        final viewsSnapshot = await db
            .collection('Places')
            .doc(placeId)
            .collection('Views')
            .get();

        final actualViewCount = viewsSnapshot.docs.length;
        final currentViewCount = placeData['ViewCount'] as int? ?? 0;

        if (actualViewCount != currentViewCount ||
            !placeData.containsKey('AverageRating')) {
          debugPrint(
            '🔧 Fixing place $placeId: ViewCount ($currentViewCount → $actualViewCount), sync AverageRating',
          );

          // Calculate average rating from distribution
          final distributionData =
              placeData['RatingDistribution'] as Map<String, dynamic>? ??
              {'5': 0, '4': 0, '3': 0, '2': 0, '1': 0};

          final Map<String, int> distribution = {
            '5': (distributionData['5'] ?? 0).toInt(),
            '4': (distributionData['4'] ?? 0).toInt(),
            '3': (distributionData['3'] ?? 0).toInt(),
            '2': (distributionData['2'] ?? 0).toInt(),
            '1': (distributionData['1'] ?? 0).toInt(),
          };

          int totalScore =
              (distribution['5']! * 5) +
              (distribution['4']! * 4) +
              (distribution['3']! * 3) +
              (distribution['2']! * 2) +
              (distribution['1']! * 1);

          int totalReviews = distribution.values.fold<int>(
            0,
            (int sum, int count) => sum + count,
          );

          double averageRating = 0.0;
          if (totalReviews > 0) {
            averageRating = double.parse(
              (totalScore / totalReviews).toStringAsFixed(2),
            );
          }

          // Update the fields (using UPPERCASE to match JSON policy)
          await placeDoc.reference.update({
            'ViewCount': actualViewCount,
            'AverageRating': averageRating,
            'ReviewCount': totalReviews,
          });

          // Also ensure Views collection exists for all places
          if (actualViewCount == 0) {
            // Create empty Views subcollection reference (no documents)
            debugPrint('📁 Created empty Views subcollection for $placeId');
          }
        }
      }

      debugPrint('✅ View count migration completed successfully!');

      // Show success message
      Get.snackbar(
        'Migration Complete',
        'View counts have been synchronized successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('❌ Migration failed: $e');
      Get.snackbar(
        'Migration Failed',
        'Error: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Increment share count
  Future<void> incrementShareCount(String placeId) async {
    try {
      final placeRef = _db.collection('Places').doc(placeId);
      await placeRef.update({'ShareCount': FieldValue.increment(1)});
    } catch (e) {
      // Ignore errors to avoid blocking UI
    }
  }
}
