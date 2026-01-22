import 'dart:async';
import 'dart:io' as html;
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:video_compress/video_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reviews_app/data/services/cloud_storage/supabase_storage_service.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../features/review/models/image_model.dart';

class MediaRepository extends GetxController {
  static MediaRepository get instance => Get.find();

  // Firebase Storage instance
  final FirebaseStorage _storage = FirebaseStorage.instance;
  // final Supabase _storage = Supabase.instance;

  /// Upload any Image using File
  Future<ImageModel> uploadImageFileInStorage({
    required html.File file,
    required String path,
    required String imageName,
  }) async {
    try {
      // Reference to the storage location
      final Reference ref = _storage.ref('$path/$imageName');

      // Upload file
      await ref.putBlob(file);

      // Get download URL
      final String downloadURL = await ref.getDownloadURL();

      // Fetch metadata
      final FullMetadata metadata = await ref.getMetadata();

      return ImageModel.fromFirebaseMetadata(
        metadata,
        path,
        imageName,
        downloadURL,
      );
    } on FirebaseException catch (e) {
      throw e.message ?? 'Firebase Error';
    } on SocketException catch (e) {
      throw e.message;
    } on PlatformException catch (e) {
      throw e.message ?? 'Platform Error';
    } catch (e) {
      throw e.toString();
    }
  }

  /// Upload Image data in Firestore
  Future<String> uploadImageFileInDatabase(ImageModel image) async {
    try {
      final data = await FirebaseFirestore.instance
          .collection("Images")
          .add(image.toJson());
      return data.id;
    } on FirebaseException catch (e) {
      throw e.message ?? 'Firebase Error';
    } on SocketException catch (e) {
      throw e.message;
    } on PlatformException catch (e) {
      throw e.message ?? 'Platform Error';
    } catch (e) {
      throw e.toString();
    }
  }

  // Fetch images from Firestore based on media category and load count
  Future<List<ImageModel>> fetchImagesFromDatabase(
    MediaCategory mediaCategory,
    int loadCount,
  ) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection("Images")
          .where("mediaCategory", isEqualTo: mediaCategory.name.toString())
          .orderBy("createdAt", descending: true)
          .limit(loadCount)
          .get();

      return querySnapshot.docs.map((e) => ImageModel.fromSnapshot(e)).toList();
    } on FirebaseException catch (e) {
      throw e.message ?? 'Firebase Error';
    } on SocketException catch (e) {
      throw e.message;
    } on PlatformException catch (e) {
      throw e.message ?? 'Platform Error';
    } catch (e) {
      throw e.toString();
    }
  }

  // Load more images from Firestore based on media category, load count, and last fetched date
  Future<List<ImageModel>> loadMoreImagesFromDatabase(
    MediaCategory mediaCategory,
    int loadCount,
    DateTime lastFetchedDate,
  ) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection("Images")
          .where("mediaCategory", isEqualTo: mediaCategory.name.toString())
          .orderBy("createdAt", descending: true)
          .startAfter([lastFetchedDate])
          .limit(loadCount)
          .get();

      return querySnapshot.docs.map((e) => ImageModel.fromSnapshot(e)).toList();
    } catch (e) {
      throw e.toString();
    }
  }

  // Fetch all images from Firebase Storage
  Future<List<ImageModel>> fetchAllImages() async {
    try {
      final ListResult result = await _storage.ref().listAll();
      final List<ImageModel> images = [];

      for (final Reference ref in result.items) {
        final String filename = ref.name;

        // Fetch download URL
        final String downloadURL = await ref.getDownloadURL();

        // Fetch metadata
        final FullMetadata metadata = await ref.getMetadata();

        images.add(
          ImageModel.fromFirebaseMetadata(metadata, '', filename, downloadURL),
        );
      }

      return images;
    } on FirebaseException catch (e) {
      throw e.message ?? 'Firebase Error';
    } on SocketException catch (e) {
      throw e.message;
    } on PlatformException catch (e) {
      throw e.message ?? 'Platform Error';
    } catch (e) {
      throw e.toString();
    }
  }

  // Delete file from Firebase Storage and corresponding document from Firestore
  Future<void> deleteFileFromStorage(ImageModel image, String path) async {
    try {
      Reference ref = FirebaseStorage.instance.refFromURL(image.url);
      await ref.delete();
      await FirebaseFirestore.instance
          .collection('Images')
          .doc(image.id)
          .delete();

      if (kDebugMode) print('File deleted successfully.');
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        if (kDebugMode) print('The file does not exist in Firebase Storage.');
      } else {
        throw e.message ?? 'Firebase Storage Error';
      }
    } on SocketException catch (e) {
      throw e.message;
    } on PlatformException catch (e) {
      throw e.message ?? 'Platform Error';
    } catch (e) {
      throw e.toString();
    }
  }

  /// -------------------------------------------------------------------------
  ///  VIDEO UPLOAD LOGIC (Optimized for Speed & Reliability)
  /// -------------------------------------------------------------------------

  /// Upload Video with Compression, Timeout & Retry Logic
  Future<String> uploadVideoFileInStorage({
    required File file,
    required String path,
    required String videoName,
    void Function(double progress)? onProgress,
  }) async {
    File? fileToUpload = file;

    // 1. COMPRESS VIDEO (Mandatory for performance)
    try {
      if (kDebugMode) print('🎥 Starting Video Compression for: $videoName');

      // Subscribe to compression progress
      final subscription = VideoCompress.compressProgress$.subscribe((
        progress,
      ) {
        if (onProgress != null) {
          // progress is 0-100
          // onProgress(progress);
          // make it take only 20% form the progress and the left is for the uploading
          onProgress(progress * 0.2);
        }
      });

      // Use MediumQuality for good balance of size vs quality (often 90% reduction)
      final MediaInfo? mediaInfo = await VideoCompress.compressVideo(
        file.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false, // Keep original, just in case
        includeAudio: true,
      );

      subscription.unsubscribe(); // Stop listening after compression is done

      if (mediaInfo != null && mediaInfo.file != null) {
        final compressedFile = mediaInfo.file;
        final originalSize = file.lengthSync();
        final compressedSize = compressedFile?.lengthSync();

        if (compressedSize != null && compressedSize < originalSize) {
          fileToUpload = compressedFile;
          if (kDebugMode) {
            print('✅ Compression Success (Reduced Size)!');
            print(
              'Original Size: ${(originalSize / 1024 / 1024).toStringAsFixed(2)} MB',
            );
            print(
              'Compressed Size: ${(compressedSize / 1024 / 1024).toStringAsFixed(2)} MB',
            );
          }
        } else {
          fileToUpload = file; // Use original if compression made it larger
          if (kDebugMode) {
            print(
              '⚠️ Compression made file larger ($compressedSize > $originalSize). Using original.',
            );
          }
        }
      } else {
        if (kDebugMode) {
          print('⚠️ Compression returned null, using original file.');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Compression failed: $e. Proceeding with original file.');
      }
      // Fallback to original file if compression fails (rare)
    }

    // 2. CHECK SIZE LIMIT (Strict 50MB for Supabase Free Tier)
    if (fileToUpload == null) throw 'Failed to prepare video for upload.';

    final int fileSize = await fileToUpload.length();
    if (fileSize > 50 * 1024 * 1024) {
      if (kDebugMode) {
        print(
          '❌ Video too large: ${(fileSize / 1024 / 1024).toStringAsFixed(2)}MB',
        );
      }
      throw 'Video is too large (${(fileSize / 1024 / 1024).toStringAsFixed(1)}MB). Max 50MB allowed.';
    }

    // 3. UPLOAD TO SUPABASE
    try {
      if (kDebugMode) {
        print('🚀 Uploading to Supabase: $videoName');
      }

      // Use the generic Supabase service
      final storageService = Get.isRegistered<AppSupabaseStorageService>()
          ? AppSupabaseStorageService.instance
          : Get.put(AppSupabaseStorageService());

      // final downloadUrl = await storageService.uploadVideoFile(
      //   path,
      //   XFile(fileToUpload.path),
      //   // bucketName: 'Videos',
      //   createUniqueName: false,
      //   allowOverwrite: true,
      //   onProgress: onProgress, // Pipe real progress
      // );
      final downloadUrl = await storageService.uploadVideoFile(
        path,
        XFile(fileToUpload.path),
        createUniqueName: false,
        allowOverwrite: true,
        onProgress: (upProgress) {
          if (onProgress != null) {
            // Start upload from 20% and finished on 100%
            onProgress(20 + (upProgress * 0.8));
          }
        },
      );

      if (kDebugMode) print('🎉 Video Upload Success: $downloadUrl');

      // Clean up compressed file cache to save space
      try {
        if (fileToUpload != file) {
          // await VideoCompress.deleteAllCache();
          await fileToUpload.delete();
        }
      } catch (_) {}

      return downloadUrl;
    } catch (e) {
      if (kDebugMode) print('❌ Upload Error: $e');
      throw 'Upload failed: $e';
    }
  }
}
