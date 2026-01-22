import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/models/place_model.dart';

import '../../../features/review/models/gallery_image_model.dart';
import '../../../localization/app_localizations.dart';
import '../categories/category_repository.dart';

class PlaceBatchWriter {
  final FirebaseFirestore _db;
  final WriteBatch _batch;

  PlaceBatchWriter({required FirebaseFirestore db})
    : _db = db,
      _batch = db.batch();

  /// Helper function to save individual images to the GalleryImages collection.
  /// Adds operations to the internal shared batch (`_batch`).
  ///
  Future<String> _getCategoryNameById(String categoryId) async {
    try {
      final repository = Get.put(CategoryRepository());
      final categoryTitle = await repository.getCategoryNameById(categoryId);
      return categoryTitle;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  void addImagesToGallery(PlaceModel place) {
    final galleryCollection = _db.collection('GalleryImages');
    final categoryTitle = _getCategoryNameById(place.categoryId);

    // Add thumbnail to gallery
    if (place.thumbnail.isNotEmpty) {
      final galleryImage = GalleryImageModel(
        id: '',
        imageUrl: place.thumbnail,
        collectionId: place.categoryId,
        collectionTitle: categoryTitle.toString(),
        timestamp: DateTime.now(),
        placeId: place.id,
        placeName: place.title,
      );
      _batch.set(galleryCollection.doc(), galleryImage.toJson());
    }

    // Add additional images if they exist
    if (place.images != null) {
      for (var imageUrl in place.images!) {
        final galleryImage = GalleryImageModel(
          id: '',
          imageUrl: imageUrl,
          collectionId: place.categoryId,
          collectionTitle: categoryTitle.toString(),
          timestamp: DateTime.now(),
          placeId: place.id,
          placeName: place.title,
          isVideo: false,
        );
        _batch.set(galleryCollection.doc(), galleryImage.toJson());
      }
    }

    // Add videos if they exist
    if (place.videos.isNotEmpty) {
      for (var videoUrl in place.videos) {
        final galleryImage = GalleryImageModel(
          id: '',
          imageUrl: videoUrl,
          collectionId: place.categoryId,
          collectionTitle: categoryTitle.toString(),
          timestamp: DateTime.now(),
          placeId: place.id,
          placeName: place.title,
          isVideo: true,
        );
        _batch.set(galleryCollection.doc(), galleryImage.toJson());
      }
    }
  }

  /// Update place with proper PhotoCount handling
  Future<void> updatePlace(PlaceModel place) async {
    final placeRef = _db.collection('Places').doc(place.id);
    final categoryTitle = await _getCategoryNameById(place.categoryId);

    // Get ALL media URLs from the PlaceModel (thumbnail + images + videos)
    final List<String> allImageUrls = [];
    final List<String> allVideoUrls = [];

    if (place.thumbnail.isNotEmpty) allImageUrls.add(place.thumbnail);
    if (place.images != null && place.images!.isNotEmpty) {
      allImageUrls.addAll(place.images!);
    }
    if (place.videos.isNotEmpty) {
      allVideoUrls.addAll(place.videos);
    }

    // Get OLD place data to calculate image count change
    final oldPlaceDoc = await placeRef.get();
    PlaceModel? oldPlace;
    if (oldPlaceDoc.exists) {
      oldPlace = PlaceModel.fromSnapshot(oldPlaceDoc);
    }

    // Calculate image count change
    int imageCountChange = 0;
    if (oldPlace != null) {
      // Calculate old image count
      int oldMediaCount = 0;
      if (oldPlace.thumbnail.isNotEmpty) oldMediaCount++;
      if (oldPlace.images != null) oldMediaCount += oldPlace.images!.length;
      if (oldPlace.videos.isNotEmpty) oldMediaCount += oldPlace.videos.length;

      // Calculate new image count
      int newMediaCount = allImageUrls.length + allVideoUrls.length;

      // Calculate change (positive if adding, negative if removing)
      imageCountChange = newMediaCount - oldMediaCount;
    } else {
      // New place (shouldn't happen in update, but just in case)
      imageCountChange = allImageUrls.length + allVideoUrls.length;
    }

    // 1. Update main place document
    _batch.update(placeRef, place.toJson());

    // Handle GalleryImages updates
    if (allImageUrls.isNotEmpty ||
        allVideoUrls.isNotEmpty ||
        oldPlace != null) {
      // Delete existing gallery images
      final existingGalleryQuery = await _db
          .collection('GalleryImages')
          .where('PlaceId', isEqualTo: place.id)
          .get();

      for (var doc in existingGalleryQuery.docs) {
        _batch.delete(doc.reference);
      }

      // Add new images to GalleryImages collection
      for (var imageUrl in allImageUrls) {
        final galleryImage = GalleryImageModel(
          id: '',
          imageUrl: imageUrl,
          collectionId: place.categoryId,
          collectionTitle: categoryTitle,
          timestamp: DateTime.now(),
          placeId: place.id,
          placeName: place.title,
          isVideo: false,
        );

        _batch.set(
          _db.collection('GalleryImages').doc(),
          galleryImage.toJson(),
        );
      }

      // Add new videos to GalleryImages collection
      for (var videoUrl in allVideoUrls) {
        final galleryImage = GalleryImageModel(
          id: '',
          imageUrl: videoUrl,
          collectionId: place.categoryId,
          collectionTitle: categoryTitle,
          timestamp: DateTime.now(),
          placeId: place.id,
          placeName: place.title,
          isVideo: true,
        );

        _batch.set(
          _db.collection('GalleryImages').doc(),
          galleryImage.toJson(),
        );
      }
    }

    // Update Collections with proper count change
    await _updateCollectionWithChange(place, imageCountChange);

    // Commit batch
    await _batch.commit();
  }

  /// Helper method to update collection with specific count change
  Future<void> _updateCollectionWithChange(
    PlaceModel place,
    int countChange,
  ) async {
    if (countChange == 0) return; // No change needed

    final repository = Get.put(CategoryRepository());
    final categoryTitle = await repository.getCategoryNameById(
      place.categoryId,
    );

    final collectionId = place.categoryId;
    final collectionDocRef = _db.collection('Collections').doc(collectionId);

    // Get ALL media URLs from place model for thumbnail
    final List<String> allImageUrls = [];
    if (place.thumbnail.isNotEmpty) allImageUrls.add(place.thumbnail);
    if (place.images != null) allImageUrls.addAll(place.images!);
    // We don't usually use video for collection thumbnail, so keeping it to images.
    // If no images but videos exist, maybe we should use a placeholder or the first video frame?
    // For now, let's keep it as is for thumbnail selection, but the count passed in is correct.

    final newPhotoUrl = allImageUrls.isNotEmpty ? allImageUrls.first : '';

    final batchUpdate = {
      'CollectionId': place.categoryId,
      'Title': categoryTitle,
      'ImageUrl': newPhotoUrl,
      'LastUpdated': FieldValue.serverTimestamp(),
      'PhotoCount': FieldValue.increment(countChange),
    };

    _batch.set(collectionDocRef, batchUpdate, SetOptions(merge: true));
  }

  /// Helper function to update/create the Collection document.
  /// Adds operation to the internal shared batch (`_batch`).
  Future<void> updateCollection(PlaceModel place) async {
    // Get all image URLs from place model
    // Get all media URLs from place model
    final List<String> allImageUrls = [];
    if (place.thumbnail.isNotEmpty) allImageUrls.add(place.thumbnail);
    if (place.images != null) allImageUrls.addAll(place.images!);

    // Count is images + videos
    final int videoCount = place.videos.length;
    final photoCountIncrement = allImageUrls.length + videoCount;

    // Use first image as the collection image
    final newPhotoUrl = allImageUrls.isNotEmpty ? allImageUrls.first : '';

    final repository = Get.put(CategoryRepository());
    final collectionId = place.categoryId;
    final categoryTitle = await repository.getCategoryNameById(
      place.categoryId,
    );

    final collectionDocRef = _db.collection('Collections').doc(collectionId);

    final batchUpdate = {
      'CollectionId': place.categoryId,
      'Title': categoryTitle,
      'ImageUrl': newPhotoUrl,
      'LastUpdated': FieldValue.serverTimestamp(),
      'PhotoCount': FieldValue.increment(photoCountIncrement),
    };

    // Add the collection update operation to the shared batch
    _batch.set(collectionDocRef, batchUpdate, SetOptions(merge: true));
  }

  /// Commits all pending operations in the batch atomically.
  Future<void> commit() => _batch.commit();
}

//-----------------------------------------------
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:get/get.dart';
// import 'package:reviews_app/features/review/models/place_model.dart';

// import '../../../features/review/models/gallery_image_model.dart';
// import '../../../localization/app_localizations.dart';
// import '../categories/category_repository.dart';

// class PlaceBatchWriter {
//   final FirebaseFirestore _db;
//   final WriteBatch _batch;

//   PlaceBatchWriter({required FirebaseFirestore db})
//     : _db = db,
//       _batch = db.batch();

//   /// Helper function to save individual images to the GalleryImages collection.
//   /// Adds operations to the internal shared batch (`_batch`).
//   ///
//   Future<String> _getCategoryNameById(String categoryId) async {
//     try {
//       final repository = Get.put(CategoryRepository());
//       final categoryTitle = await repository.getCategoryNameById(categoryId);
//       return categoryTitle;
//     } catch (e) {
//       // throw 'Failed to fetch category name: ${e.toString()}';
//       throw txt.somethingWentWrong;
//     }
//   }

//   /// Decrement PhotoCount when images are removed
//   Future<void> decrementCollectionPhotoCount(
//     String categoryId,
//     int countToRemove,
//   ) async {
//     if (countToRemove <= 0) return;

//     final collectionDocRef = _db.collection('Collections').doc(categoryId);

//     await collectionDocRef.update({
//       'PhotoCount': FieldValue.increment(-countToRemove),
//       'LastUpdated': FieldValue.serverTimestamp(),
//     });
//   }

//   /// Increment PhotoCount when images are added
//   Future<void> incrementCollectionPhotoCount(
//     String categoryId,
//     int countToAdd,
//   ) async {
//     if (countToAdd <= 0) return;

//     final collectionDocRef = _db.collection('Collections').doc(categoryId);

//     await collectionDocRef.update({
//       'PhotoCount': FieldValue.increment(countToAdd),
//       'LastUpdated': FieldValue.serverTimestamp(),
//     });
//   }

//   void addImagesToGallery(PlaceModel place) {
//     final galleryCollection = _db.collection('GalleryImages');
//     final categoryTitle = _getCategoryNameById(place.categoryId);

//     // Add thumbnail to gallery
//     if (place.thumbnail.isNotEmpty) {
//       final galleryImage = GalleryImageModel(
//         id: '',
//         imageUrl: place.thumbnail,
//         collectionId: place.categoryId,
//         collectionTitle: categoryTitle.toString(),
//         timestamp: DateTime.now(),
//         placeId: place.id,
//         placeName: place.title,
//       );
//       _batch.set(galleryCollection.doc(), galleryImage.toJson());
//     }

//     // Add additional images if they exist
//     if (place.images != null) {
//       for (var imageUrl in place.images!) {
//         final galleryImage = GalleryImageModel(
//           id: '',
//           imageUrl: imageUrl,
//           collectionId: place.categoryId,
//           collectionTitle: categoryTitle.toString(),
//           timestamp: DateTime.now(),
//           placeId: place.id,
//           placeName: place.title,
//         );
//         _batch.set(galleryCollection.doc(), galleryImage.toJson());
//       }
//     }
//   }

//   /// In PlaceBatchWriter class
//   // Future<void> updatePlace(PlaceModel place) async {
//   //   final placeRef = _db.collection('Places').doc(place.id);
//   //   final categoryTitle = await _getCategoryNameById(place.categoryId);

//   //   // Get ALL image URLs from the PlaceModel (thumbnail + images)
//   //   final List<String> allImageUrls = [];

//   //   // Add thumbnail if it exists
//   //   if (place.thumbnail.isNotEmpty) {
//   //     allImageUrls.add(place.thumbnail);
//   //   }

//   //   // Add additional images if they exist
//   //   if (place.images != null && place.images!.isNotEmpty) {
//   //     allImageUrls.addAll(place.images!);
//   //   }

//   //   // 1. Update main place document
//   //   _batch.update(placeRef, place.toJson());

//   //   // Only update GalleryImages if there are images
//   //   if (allImageUrls.isNotEmpty) {
//   //     // 2. Delete existing gallery images
//   //     final existingGalleryQuery = await _db
//   //         .collection('GalleryImages')
//   //         .where('PlaceId', isEqualTo: place.id)
//   //         .get();

//   //     for (var doc in existingGalleryQuery.docs) {
//   //       _batch.delete(doc.reference);
//   //     }

//   //     // 3. Add updated images to GalleryImages collection
//   //     for (var imageUrl in allImageUrls) {
//   //       final galleryImage = GalleryImageModel(
//   //         id: '',
//   //         imageUrl: imageUrl,
//   //         collectionId: place.categoryId,
//   //         collectionTitle: categoryTitle,
//   //         timestamp: DateTime.now(),
//   //         placeId: place.id,
//   //         placeName: place.title,
//   //       );

//   //       _batch.set(
//   //         _db.collection('GalleryImages').doc(),
//   //         galleryImage.toJson(),
//   //       );
//   //     }

//   //     // 4. Update Collections (but you need to modify updateCollection to accept PlaceModel)
//   //     // Option A: Call your existing updateCollection method
//   //     await updateCollection(place);
//   //   }

//   //   // 5. Commit batch
//   //   await _batch.commit();
//   // }

//   Future<void> updatePlace(PlaceModel place) async {
//     final placeRef = _db.collection('Places').doc(place.id);
//     final categoryTitle = await _getCategoryNameById(place.categoryId);

//     // Get ALL image URLs from the PlaceModel (thumbnail + images)
//     final List<String> allImageUrls = [];
//     if (place.thumbnail.isNotEmpty) allImageUrls.add(place.thumbnail);
//     if (place.images != null && place.images!.isNotEmpty) {
//       allImageUrls.addAll(place.images!);
//     }

//     // Get OLD place data to calculate image count change
//     final oldPlaceDoc = await placeRef.get();
//     PlaceModel? oldPlace;
//     if (oldPlaceDoc.exists) {
//       oldPlace = PlaceModel.fromSnapshot(oldPlaceDoc);
//     }

//     // Calculate image count change
//     int imageCountChange = 0;
//     if (oldPlace != null) {
//       // Calculate old image count
//       int oldImageCount = 0;
//       if (oldPlace.thumbnail.isNotEmpty) oldImageCount++;
//       if (oldPlace.images != null) oldImageCount += oldPlace.images!.length;

//       // Calculate new image count
//       int newImageCount = allImageUrls.length;

//       // Calculate change (positive if adding, negative if removing)
//       imageCountChange = newImageCount - oldImageCount;
//     } else {
//       // New place (shouldn't happen in update, but just in case)
//       imageCountChange = allImageUrls.length;
//     }

//     // 1. Update main place document
//     _batch.update(placeRef, place.toJson());

//     // Handle GalleryImages updates
//     if (allImageUrls.isNotEmpty || oldPlace != null) {
//       // Delete existing gallery images
//       final existingGalleryQuery = await _db
//           .collection('GalleryImages')
//           .where('PlaceId', isEqualTo: place.id)
//           .get();

//       for (var doc in existingGalleryQuery.docs) {
//         _batch.delete(doc.reference);
//       }

//       // Add new images to GalleryImages collection
//       for (var imageUrl in allImageUrls) {
//         final galleryImage = GalleryImageModel(
//           id: '',
//           imageUrl: imageUrl,
//           collectionId: place.categoryId,
//           collectionTitle: categoryTitle,
//           timestamp: DateTime.now(),
//           placeId: place.id,
//           placeName: place.title,
//         );

//         _batch.set(
//           _db.collection('GalleryImages').doc(),
//           galleryImage.toJson(),
//         );
//       }
//     }

//     // Update Collections with proper count change
//     await _updateCollectionWithChange(place, imageCountChange);

//     // Commit batch
//     await _batch.commit();
//   }

//   /// Helper method to update collection with specific count change
//   Future<void> _updateCollectionWithChange(
//     PlaceModel place,
//     int countChange,
//   ) async {
//     if (countChange == 0) return; // No change needed

//     final repository = Get.put(CategoryRepository());
//     final categoryTitle = await repository.getCategoryNameById(
//       place.categoryId,
//     );

//     final collectionId = place.categoryId;
//     final collectionDocRef = _db.collection('Collections').doc(collectionId);

//     // Get ALL image URLs from place model for thumbnail
//     final List<String> allImageUrls = [];
//     if (place.thumbnail.isNotEmpty) allImageUrls.add(place.thumbnail);
//     if (place.images != null) allImageUrls.addAll(place.images!);

//     final newPhotoUrl = allImageUrls.isNotEmpty ? allImageUrls.first : '';

//     final batchUpdate = {
//       'CollectionId': place.categoryId,
//       'Title': categoryTitle,
//       'ImageUrl': newPhotoUrl,
//       'LastUpdated': FieldValue.serverTimestamp(),
//       'PhotoCount': FieldValue.increment(countChange),
//     };

//     _batch.set(collectionDocRef, batchUpdate, SetOptions(merge: true));
//   }

//   /// Update GalleryImages collection for an existing place
//   void updateGalleryImages(PlaceModel place, List<String> allImageUrls) async {
//     final galleryCollection = _db.collection('GalleryImages');
//     final categoryTitle = await _getCategoryNameById(place.categoryId);

//     // 1. Delete existing gallery images for this place
//     final existingImages = await galleryCollection
//         .where('PlaceId', isEqualTo: place.id)
//         .get();

//     for (var doc in existingImages.docs) {
//       _batch.delete(doc.reference);
//     }

//     // 2. Add all new images to GalleryImages collection
//     for (var imageUrl in allImageUrls) {
//       final galleryImage = GalleryImageModel(
//         id: '',
//         imageUrl: imageUrl,
//         collectionId: place.categoryId,
//         collectionTitle: categoryTitle.toString(),
//         timestamp: DateTime.now(),
//         placeId: place.id,
//         placeName: place.title,
//       );

//       _batch.set(galleryCollection.doc(), galleryImage.toJson());
//     }
//   }

//   /// Helper function to update/create the Collection document.
//   /// Adds operation to the internal shared batch (`_batch`).
//   Future<void> updateCollection(PlaceModel place) async {
//     // final newPhotoUrl = place.images!.first;
//     // final photoCountIncrement = place.images!.length;

//     // Get all image URLs from place model
//     final List<String> allImageUrls = [];
//     if (place.thumbnail.isNotEmpty) allImageUrls.add(place.thumbnail);
//     if (place.images != null) allImageUrls.addAll(place.images!);

//     // Use first image as the collection image
//     final newPhotoUrl = allImageUrls.isNotEmpty ? allImageUrls.first : '';
//     final photoCountIncrement = allImageUrls.length;

//     final repository = Get.put(CategoryRepository());

//     // final collectionId = categoryTitle;
//     final collectionId = place.categoryId;
//     final categoryTitle = await repository.getCategoryNameById(
//       place.categoryId,
//     );
//     //     .trim()
//     //     .replaceAll(' ', '_')
//     //     .toLowerCase();
//     final collectionDocRef = _db.collection('Collections').doc(collectionId);

//     final batchUpdate = {
//       'CollectionId': place.categoryId,
//       'Title': categoryTitle,
//       'ImageUrl': newPhotoUrl,
//       'LastUpdated': FieldValue.serverTimestamp(),
//       'PhotoCount': FieldValue.increment(photoCountIncrement),
//     };

//     // Add the collection update operation to the shared batch
//     _batch.set(collectionDocRef, batchUpdate, SetOptions(merge: true));
//   }

//   /// Commits all pending operations in the batch atomically.
//   Future<void> commit() => _batch.commit();
// }
