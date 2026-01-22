import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../localization/app_localizations.dart';

class AppSupabaseStorageService extends GetxController {
  static AppSupabaseStorageService get instance => Get.find();
  final supaBase = Supabase.instance.client;

  /// Upload Local Assets from IDE
  Future<Uint8List> getImageDataFromAssets(String path) async {
    try {
      final byteData = await rootBundle.load(path);
      return byteData.buffer.asUint8List();
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Upload Image using ImageData
  Future<String> uploadImageData(
    String path,
    Uint8List image,
    String name, {
    String bucketName = 'Images',
    bool createUniqueName = false,
  }) async {
    try {
      final fileName = createUniqueName
          ? '$path/${const Uuid().v4()}_$name'
          : '$path/$name';

      await supaBase.storage
          .from(bucketName)
          .uploadBinary(
            fileName,
            image,
            fileOptions: const FileOptions(upsert: true),
          );

      return supaBase.storage.from(bucketName).getPublicUrl(fileName);
    } on StorageException catch (e) {
      throw 'Supabase Storage Error: ${e.message}';
    } catch (e) {
      throw 'Failed to upload image: $e';
    }
  }

  /// Upload Image using XFile
  Future<String> uploadImageFile(
    String path,
    XFile image, {
    String bucketName = 'Images',
    bool createUniqueName = false,
  }) async {
    try {
      final fileName = createUniqueName
          ? '$path/${const Uuid().v4()}_${image.name}'
          : '$path/${image.name}';

      final bytes = await image.readAsBytes();

      await supaBase.storage
          .from(bucketName)
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );

      return supaBase.storage.from(bucketName).getPublicUrl(fileName);
    } on StorageException catch (e) {
      throw 'Supabase Storage Error: ${e.message}';
    } catch (e) {
      throw 'Failed to upload image: $e';
    }
  }

  /// Upload Video with Progress (Restored Working Logic)
  Future<String> uploadVideoFile(
    String path,
    XFile videoFile, {
    String bucketName = 'Images',
    bool createUniqueName = false,
    bool allowOverwrite = false,
    void Function(double)? onProgress,
  }) async {
    try {
      // Validate video file
      final String lowPath = videoFile.path.toLowerCase();
      if (!lowPath.endsWith('.mp4') &&
          !lowPath.endsWith('.mov') &&
          !lowPath.endsWith('.avi') &&
          !lowPath.endsWith('.webm') &&
          !lowPath.endsWith('.mkv')) {
        throw 'Unsupported video format. Please use MP4, MOV, AVI, WebM, or MKV';
      }

      // Read file size
      final file = File(videoFile.path);
      final fileSize = await file.length();
      const maxFileSize = 100 * 1024 * 1024; // 100MB limit

      if (fileSize > maxFileSize) {
        throw 'Video file is too large. Maximum size is 100MB';
      }

      final String fileName = createUniqueName
          ? '${const Uuid().v4()}_${videoFile.name}'
          : videoFile.name;

      final String filePath = '$path/$fileName';
      final bytes = await videoFile.readAsBytes();

      debugPrint('🚀 Starting upload for $filePath to $bucketName');

      // Upload with proper options
      await supaBase.storage
          .from(bucketName)
          .uploadBinary(
            filePath,
            bytes,
            retryAttempts: 3,
            fileOptions: FileOptions(
              upsert: allowOverwrite,
              contentType: _getVideoContentType(videoFile.path),
            ),
          );

      // Note: uploadBinary in current supabase_flutter doesn't return progress via onProgress
      // in the same way 'upload' does, but we keep the parameter for interface compatibility.
      // If progress is strictly needed, the UI will rely on the compression stage progress.
      if (onProgress != null) {
        onProgress(1.0); // Mark as complete once uploadBinary finishes
      }

      // Get public URL
      final url = supaBase.storage.from(bucketName).getPublicUrl(filePath);

      debugPrint('✅ Video uploaded successfully: $url');
      return url;
    } on StorageException catch (e) {
      throw 'Supabase Storage Error: ${e.message}';
    } on SocketException catch (e) {
      throw 'Network Error: ${e.message}';
    } on PlatformException catch (e) {
      throw 'Platform Exception: ${e.message}';
    } catch (e) {
      throw 'Failed to upload video: $e';
    }
  }

  // Helper method to determine content type
  String _getVideoContentType(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    switch (extension) {
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'avi':
        return 'video/x-msvideo';
      case 'webm':
        return 'video/webm';
      case 'mkv':
        return 'video/x-matroska';
      default:
        return 'video/mp4';
    }
  }
}
