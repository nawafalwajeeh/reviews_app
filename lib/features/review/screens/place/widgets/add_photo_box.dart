import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:video_compress/video_compress.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

import '../../../../../localization/app_localizations.dart';
import '../../../../../utils/constants/sizes.dart';

class AddPhotoBox extends StatelessWidget {
  const AddPhotoBox({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PlaceController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);

    return Obx(() {
      final selectedImages = controller.selectedLocalImageFiles;
      final selectedVideos = controller.selectedVideoFiles;
      final bool hasMedia =
          selectedImages.isNotEmpty || selectedVideos.isNotEmpty;

      return Column(
        children: [
          GestureDetector(
            onTap: hasMedia
                ? null
                : () => _showMediaPickerOptions(context, controller),
            child: Container(
              decoration: BoxDecoration(
                color: dark ? AppColors.dark : AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.spaceBtwItems),
                border: Border.all(
                  color: dark ? AppColors.darkGrey : AppColors.grey,
                ),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    color: Color(0x1A000000),
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: hasMedia
                  ? _buildMediaPreview(
                      context,
                      controller,
                      selectedImages,
                      selectedVideos,
                    )
                  : _buildEmptyState(context, controller),
            ),
          ),

          if (hasMedia) ...[const SizedBox(height: AppSizes.md)],
        ],
      );
    });
  }

  void _showMediaPickerOptions(
    BuildContext context,
    PlaceController controller,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(txt.addPhotos),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickAndHandleLocalImages();
                },
              ),
              ListTile(
                leading: const Icon(Icons.video_library),
                // title: Text(txt.pickVideo),
                title: Text(txt.addVideos),

                onTap: () {
                  Navigator.pop(context);
                  controller.pickVideo();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Widget for the empty state
  Widget _buildEmptyState(BuildContext context, PlaceController controller) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.primaryColor,
              size: 48,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              // txt.addPhotosAndVideos,
              txt.addPhotosAndVideos,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.primaryColor),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              // txt.uploadPhotosAndVideos,
              // txt.addPhoto,
              txt.uploadPhotos(controller.maxImages, controller.maxVideos),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppHelperFunctions.isDarkMode(context)
                    ? AppColors.white
                    : AppColors.dark,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Widget to display selected images and videos
  Widget _buildMediaPreview(
    BuildContext context,
    PlaceController controller,
    List<File> images,
    List<File> videos,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.sm),
        child: Wrap(
          spacing: AppSizes.sm,
          runSpacing: AppSizes.sm,
          children: [
            // 1. Display Selected Images
            ...List.generate(images.length, (index) {
              return _buildMediaTile(
                mediaFile: images[index],
                onRemove: () => controller.removeLocalImage(index),
                isVideo: false,
              );
            }),

            // 2. Display Selected Videos
            ...List.generate(videos.length, (index) {
              return _buildMediaTile(
                mediaFile: videos[index],
                onRemove: () => controller.removeVideo(index),
                isVideo: true,
              );
            }),

            // 3. Add Photo Button (if not max)
            if (images.length < PlaceController.instance.maxImages)
              _buildAddButton(
                icon: Icons.add_a_photo,
                onTap: controller.pickAndHandleLocalImages,
                // tooltip: txt.addPhoto,
                tooltip: txt.pickPhotos,
              ),

            // 4. Add Video Button (if not max)
            if (videos.length < controller.maxVideos)
              _buildAddButton(
                icon: Icons.video_call,
                onTap: controller.pickVideo,
                // tooltip: txt.addVideo,
                tooltip: txt.pickVideo,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaTile({
    required File mediaFile,
    required VoidCallback onRemove,
    required bool isVideo,
  }) {
    const double itemSize = 100.0;
    return SizedBox(
      width: itemSize,
      height: itemSize,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusSm),
            child: isVideo
                ? FutureBuilder<File>(
                    future: VideoCompress.getFileThumbnail(mediaFile.path),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done &&
                          snapshot.data != null) {
                        return Stack(
                          children: [
                            Image.file(
                              snapshot.data!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                            Container(
                              color: Colors.black26,
                              width: double.infinity,
                              height: double.infinity,
                              child: const Icon(
                                Icons.play_circle_outline,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ],
                        );
                      }
                      return Container(
                        color: Colors.black12,
                        width: double.infinity,
                        height: double.infinity,
                        child: const Icon(
                          Icons.videocam,
                          size: 40,
                          color: Colors.black54,
                        ),
                      );
                    },
                  )
                : Image.file(
                    mediaFile,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Icon(
                  Icons.close,
                  size: 20,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          if (isVideo)
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  txt.videoLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAddButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    const double itemSize = 100.0;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: itemSize,
          height: itemSize,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.light,
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusSm),
              border: Border.all(color: AppColors.darkerGrey),
            ),
            child: Center(
              child: Icon(icon, color: AppColors.darkerGrey, size: 30),
            ),
          ),
        ),
      ),
    );
  }
}
