// lib/features/review/widgets/place_media_display.dart
import 'package:flutter/material.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/common/widgets/video/video_player_widget.dart';

class PlaceMediaDisplay extends StatefulWidget {
  final PlaceModel place;
  final bool showAll;

  const PlaceMediaDisplay({
    super.key,
    required this.place,
    this.showAll = false,
  });

  @override
  State<PlaceMediaDisplay> createState() => _PlaceMediaDisplayState();
}

class _PlaceMediaDisplayState extends State<PlaceMediaDisplay> {
  late PageController _pageController;
  int _currentPage = 0;
  bool _showVideoPlayer = false;
  String? _currentVideoUrl;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> get allMedia {
    final List<String> media = [];

    // Add thumbnail
    if (widget.place.thumbnail.isNotEmpty) {
      media.add(widget.place.thumbnail);
    }

    // Add images
    if (widget.place.images != null) {
      media.addAll(widget.place.images!);
    }

    // Add videos
    if (widget.place.videos.isNotEmpty) {
      media.addAll(widget.place.videos);
    }

    return media;
  }

  List<String> get videos {
    return widget.place.videos;
  }

  @override
  Widget build(BuildContext context) {
    final hasMedia = allMedia.isNotEmpty;
    final hasVideos = videos.isNotEmpty;

    if (!hasMedia) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.light,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_library, size: 48, color: AppColors.darkGrey),
              SizedBox(height: AppSizes.sm),
              Text(
                // 'No media available',
                txt.noMediaAvailable,
                style: TextStyle(color: AppColors.darkGrey),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Media Gallery
        SizedBox(
          height: 300,
          child: Stack(
            children: [
              // Media PageView
              PageView.builder(
                controller: _pageController,
                itemCount: allMedia.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final mediaUrl = allMedia[index];
                  final isVideo = widget.place.videos.contains(mediaUrl);

                  return GestureDetector(
                    onTap: isVideo
                        ? () {
                            setState(() {
                              _showVideoPlayer = true;
                              _currentVideoUrl = mediaUrl;
                            });
                          }
                        : null, // Depending on requirement, maybe open image viewer?
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppSizes.borderRadiusMd,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSizes.borderRadiusMd,
                        ),
                        child: Stack(
                          children: [
                            if (!isVideo)
                              CachedNetworkImage(
                                imageUrl: mediaUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                placeholder: (context, url) => Container(
                                  color: AppColors.light,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: AppColors.light,
                                  child: Center(
                                    child: Icon(Icons.broken_image),
                                  ),
                                ),
                              )
                            else
                              Container(
                                color: Colors
                                    .black, // Placeholder background for video
                                width: double.infinity,
                                height: double.infinity,
                                child: Center(
                                  child: Icon(
                                    Icons.videocam,
                                    color: Colors.white70,
                                    size: 50,
                                  ),
                                ),
                              ),

                            // Video overlay
                            if (isVideo)
                              Container(
                                color: Colors.black.withValues(alpha: 0.3),
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.5,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 50,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Page Indicator
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    allMedia.length,
                    (index) => Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? AppColors.primaryColor
                            : Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
              ),

              // Media Type Indicator
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.photo, size: 16, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        '${allMedia.length}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (hasVideos) ...[
                        SizedBox(width: 8),
                        Icon(Icons.videocam, size: 16, color: Colors.red),
                        SizedBox(width: 4),
                        Text(
                          '${videos.length}',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Video Player Modal
        if (_showVideoPlayer && _currentVideoUrl != null)
          _buildVideoPlayerModal(context),
      ],
    );
  }

  Widget _buildVideoPlayerModal(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        height: 300,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        ),
        child: Stack(
          children: [
            // Video Player
            Center(
              child: VideoPlayerWidget(
                videoUrl: _currentVideoUrl!,
                // thumbnailUrl: widget.place.videoThumbnail, // Not available
              ),
            ),

            // Close button
            Positioned(
              top: 16,
              right: 16,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _showVideoPlayer = false;
                    _currentVideoUrl = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
