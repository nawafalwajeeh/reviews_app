import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:video_compress/video_compress.dart';
import '../../../../../localization/app_localizations.dart';

class PostMediaBox extends StatelessWidget {
  const PostMediaBox({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PostController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);

    return Obx(() {
      final selectedImages = controller.selectedImages;
      final selectedVideos = controller.selectedVideos;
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
          if (hasMedia) const SizedBox(height: AppSizes.md),
        ],
      );
    });
  }

  void _showMediaPickerOptions(
    BuildContext context,
    PostController controller,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(AppLocalizations.of(context).addPhotos),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickImages();
                },
              ),
              ListTile(
                leading: const Icon(Icons.video_library),
                title: Text(AppLocalizations.of(context).addVideos),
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

  Widget _buildEmptyState(BuildContext context, PostController controller) {
    return SizedBox(
      height: 160,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.primaryColor,
              size: 40,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              // AppLocalizations.of(context).addPhotosVideo,
              // txt.addPhotosVideos(),
              txt.uploadPhotos(controller.maxImages, controller.maxVideos),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.primaryColor),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              AppLocalizations.of(context).shareWhatYouSaw,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaPreview(
    BuildContext context,
    PostController controller,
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
            ...List.generate(images.length, (index) {
              return _buildMediaTile(
                mediaFile: images[index],
                onRemove: () => controller.removeImage(index),
                isVideo: false,
              );
            }),
            ...List.generate(videos.length, (index) {
              return _buildMediaTile(
                mediaFile: videos[index],
                onRemove: () => controller.removeVideo(index),
                isVideo: true,
              );
            }),
            if (images.length < controller.maxImages)
              _buildAddButton(
                icon: Icons.add_a_photo,
                onTap: controller.pickImages,
                tooltip: AppLocalizations.of(context).addPhoto,
              ),
            if (videos.length < controller.maxVideos)
              _buildAddButton(
                icon: Icons.video_call,
                onTap: controller.pickVideo,
                tooltip: AppLocalizations.of(context).addVideo,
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
    const double itemSize = 80.0;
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
                              child: const Center(
                                child: Icon(
                                  Icons.play_circle_outline,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                      return Container(
                        color: Colors.black12,
                        child: const Center(
                          child: Icon(
                            Icons.videocam,
                            size: 30,
                            color: Colors.black54,
                          ),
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
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(2),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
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
    const double itemSize = 80.0;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: itemSize,
          height: itemSize,
          decoration: BoxDecoration(
            color: AppColors.light,
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusSm),
            border: Border.all(color: AppColors.darkerGrey),
          ),
          child: Center(
            child: Icon(icon, color: AppColors.darkerGrey, size: 24),
          ),
        ),
      ),
    );
  }
}
