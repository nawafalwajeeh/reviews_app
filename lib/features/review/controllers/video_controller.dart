import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:video_compress/video_compress.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
// import 'package:reviews_app/data/services/cloud_storage/supabase_storage_service.dart';
import 'package:reviews_app/data/repositories/media/media_repository.dart';
import '../../../localization/app_localizations.dart';

class VideoController extends GetxController {
  static VideoController get instance => Get.find();

  final Rx<File?> selectedVideo = Rx<File?>(null);
  final RxBool isCompressing = false.obs;
  final RxBool isUploading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxString uploadStatus = ''.obs;
  final RxString uploadedSizeStr = ''.obs;
  final RxString totalSizeStr = ''.obs;

  /// Pick Video from Gallery
  Future<void> pickVideo() async {
    try {
      // Check permissions logic remains the same...
      // Simple permission request logic
      PermissionStatus status;
      if (Platform.isAndroid) {
        Map<Permission, PermissionStatus> statuses = await [
          Permission.storage,
          Permission.videos,
        ].request();

        final storageStatus = statuses[Permission.storage];
        final videosStatus = statuses[Permission.videos];

        if (storageStatus == PermissionStatus.permanentlyDenied ||
            videosStatus == PermissionStatus.permanentlyDenied) {
          AppLoaders.warningSnackBar(
            title: txt.permissionsRequired,
            message: txt.enableVideoAccess,
          );
          await openAppSettings();
          return;
        }
      }

      final picker = ImagePicker();
      final pickedFile = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);

        int sizeInBytes = file.lengthSync();
        double sizeInMb = sizeInBytes / (1024 * 1024);
        if (sizeInMb > 500) {
          // Increased limit as we compress anyway
          AppLoaders.warningSnackBar(
            title: txt.videoTooLarge,
            message: txt.selectSmallerVideo,
          );
          return;
        }

        selectedVideo.value = file;
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.errorPickingVideo,
        message: e.toString(),
      );
    }
  }

  /// Compress Video
  Future<File?> compressVideo(
    File file, {
    VideoQuality quality =
        VideoQuality.MediumQuality, // Default to Medium for speed
  }) async {
    try {
      isCompressing.value = true;
      final MediaInfo? info = await VideoCompress.compressVideo(
        file.path,
        quality: quality,
        deleteOrigin: false,
        includeAudio: true,
      );
      return info?.file;
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.compressionError,
        message: e.toString(),
      );
      return null;
    } finally {
      isCompressing.value = false;
    }
  }

  /// Upload Video to Firebase Storage (via MediaRepository)
  Future<String> uploadVideo(File videoFile, String placeId) async {
    try {
      isUploading.value = true;
      uploadProgress.value = 0.01;
      uploadStatus.value = txt.uploading;
      // uploadStatus.value = 'Uploading';

      final int fileSizeInBytes = await videoFile.length();
      totalSizeStr.value =
          '${(fileSizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';

      final mediaRepository = Get.put(MediaRepository());
      final userId = AuthenticationRepository.instance.getUserID;
      final String storagePath = 'Places/Videos/$userId/$placeId';
      final String videoName =
          'VIDEO_${DateTime.now().millisecondsSinceEpoch}.mp4';

      final url = await mediaRepository.uploadVideoFileInStorage(
        file: videoFile,
        path: storagePath,
        videoName: videoName,
        onProgress: (progress) {
          uploadProgress.value = progress;
          final double uploadedMB =
              (progress * fileSizeInBytes) / (1024 * 1024);
          uploadedSizeStr.value = '${uploadedMB.toStringAsFixed(1)} MB';
        },
      );

      return url;
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.uploadError, message: e.toString());
      rethrow;
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      uploadStatus.value = '';
      uploadedSizeStr.value = '';
      totalSizeStr.value = '';
    }
  }

  void clearSelectedVideo() {
    selectedVideo.value = null;
    uploadProgress.value = 0.0;
  }
}
