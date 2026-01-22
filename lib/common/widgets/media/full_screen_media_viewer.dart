import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/common/widgets/video/video_player_widget.dart';
import 'package:reviews_app/utils/constants/colors.dart';

class FullScreenMediaViewer extends StatefulWidget {
  final List<String> images;
  final List<String> videos;
  final int initialIndex;

  const FullScreenMediaViewer({
    super.key,
    required this.images,
    required this.videos,
    this.initialIndex = 0,
  });

  @override
  State<FullScreenMediaViewer> createState() => _FullScreenMediaViewerState();
}

class _FullScreenMediaViewerState extends State<FullScreenMediaViewer> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  void _onPageChanged(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Gallery
          PhotoViewGallery.builder(
            scrollPhysics: const BouncingScrollPhysics(),
            builder: (BuildContext context, int index) {
              final isImage = index < widget.images.length;

              if (isImage) {
                return PhotoViewGalleryPageOptions(
                  imageProvider: CachedNetworkImageProvider(
                    widget.images[index],
                  ),
                  initialScale: PhotoViewComputedScale.contained,
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2,
                  heroAttributes: PhotoViewHeroAttributes(
                    tag: widget.images[index],
                  ),
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.error, color: Colors.white),
                  ),
                );
              } else {
                final videoUrl = widget.videos[index - widget.images.length];
                return PhotoViewGalleryPageOptions.customChild(
                  child: Center(
                    child: VideoPlayerWidget(
                      videoUrl: videoUrl,
                      autoPlay: true,
                      looping: true,
                      showCustomControls: true,
                      fit: BoxFit.contain,
                      // Ensure video controls don't conflict excessively,
                      // mostly tap to show controls works fine.
                    ),
                  ),
                  childSize: MediaQuery.of(context).size,
                  initialScale: PhotoViewComputedScale.contained,
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.contained,
                  heroAttributes: PhotoViewHeroAttributes(tag: videoUrl),
                  // Disable gesture detection for video to allow video player controls to work
                  // gestureDetectorBehavior: HitTestBehavior.translucent,
                );
              }
            },
            itemCount: widget.images.length + widget.videos.length,
            loadingBuilder: (context, event) => const Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            ),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
            pageController: PageController(initialPage: widget.initialIndex),
            onPageChanged: _onPageChanged,
          ),

          // Header (Close Button & Counter)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Close Button
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                ),

                // Counter
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${currentIndex + 1} / ${widget.images.length + widget.videos.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
