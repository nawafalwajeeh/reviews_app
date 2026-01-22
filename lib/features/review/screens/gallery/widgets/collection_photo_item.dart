import 'package:flutter/material.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../models/gallery_image_model.dart';
import 'gallery_image_viewer_helper.dart';
import 'dart:typed_data';
import 'package:video_thumbnail/video_thumbnail.dart';

/// Separate component for a single image tile within the Collection screen.
// In CollectionPhotoItem class
class CollectionPhotoItem extends StatelessWidget {
  const CollectionPhotoItem({
    super.key,
    required this.imageUrl,
    required this.galleryImages,
    required this.index,
  });

  final String imageUrl;
  final List<GalleryImageModel> galleryImages;
  final int index;
  static const double itemHeight = 120.0;
  static const double itemWidth = 80.0;

  @override
  Widget build(BuildContext context) {
    final imageModel = galleryImages[index];
    final isVideo = imageModel.isVideo;

    return GestureDetector(
      onTap: () {
        GalleryImageViewerHelper.openGalleryImageViewer(
          galleryImages: galleryImages,
          initialIndex: index,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        child: Container(
          width: itemWidth,
          height: itemHeight,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            boxShadow: [
              BoxShadow(
                blurRadius: 5,
                color: Colors.black.withValues(alpha: 0.05),
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: isVideo
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    FutureBuilder<Uint8List?>(
                      future: VideoThumbnail.thumbnailData(
                        video: imageUrl,
                        imageFormat: ImageFormat.JPEG,
                        maxWidth: 200, // Small thumbnail
                        quality: 50,
                      ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done &&
                            snapshot.data != null) {
                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.cover,
                          );
                        }
                        return const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      },
                    ),
                    const Center(
                      child: Icon(
                        Icons.play_circle_fill,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                )
              : Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.red.shade100,
                    child: const Center(
                      child: Icon(Icons.broken_image, color: Colors.red),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
