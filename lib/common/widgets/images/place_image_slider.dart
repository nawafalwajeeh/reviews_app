import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class MediaItem {
  final String url;
  final bool isVideo;
  final String? thumbnail;

  MediaItem({required this.url, required this.isVideo, this.thumbnail});
}

class PlaceImageSlider extends StatefulWidget {
  final String thumbnail;
  final List<String>? images;
  final List<String>? videos;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final bool darkMode;
  final bool showIndicators;
  final bool autoPlay;
  final Duration autoPlayInterval;
  final Alignment gradientStart;
  final Alignment gradientEnd;
  final bool showImageCount;

  const PlaceImageSlider({
    super.key,
    required this.thumbnail,
    this.images,
    this.videos,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.darkMode,
    this.showIndicators = true,
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.gradientStart = Alignment.topCenter,
    this.gradientEnd = Alignment.bottomCenter,
    this.showImageCount = true,
  });

  @override
  State<PlaceImageSlider> createState() => _PlaceImageSliderState();
}

class _PlaceImageSliderState extends State<PlaceImageSlider> {
  final PageController _pageController = PageController();
  late List<MediaItem> _mediaItems;
  int _currentPage = 0;
  Timer? _autoPlayTimer;
  bool _isUserInteracting = false;
  final bool _isAutoPlayActive = true;

  @override
  void initState() {
    super.initState();
    _initializeMediaItems();
    _initializeAutoPlay();
  }

  void _initializeMediaItems() {
    _mediaItems = [];

    // Add thumbnail first
    _mediaItems.add(MediaItem(url: widget.thumbnail, isVideo: false));

    // Add other images
    if (widget.images != null) {
      for (var image in widget.images!) {
        _mediaItems.add(MediaItem(url: image, isVideo: false));
      }
    }

    // Add videos
    if (widget.videos != null) {
      for (var video in widget.videos!) {
        _mediaItems.add(
          MediaItem(
            url: video,
            isVideo: true,
            thumbnail: widget.thumbnail, // Use thumbnail as video poster
          ),
        );
      }
    }
  }

  bool get hasMultipleMedia => _mediaItems.length > 1;

  void _initializeAutoPlay() {
    if (widget.autoPlay && hasMultipleMedia && _isAutoPlayActive) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _startAutoPlay();
        }
      });
    }
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (mounted && !_isUserInteracting && _isAutoPlayActive) {
        // Don't auto-slide when on video page
        if (_mediaItems[_currentPage].isVideo) {
          return;
        }

        if (_currentPage < _mediaItems.length - 1) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else {
          _pageController.animateToPage(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
  }

  void _handleUserInteraction() {
    if (!_isUserInteracting) {
      _isUserInteracting = true;
      _stopAutoPlay();

      // Restart auto-play after 5 seconds of inactivity
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && _isUserInteracting) {
          _isUserInteracting = false;
          _initializeAutoPlay();
        }
      });
    } else {
      // Reset the timer on continuous interaction
      _isUserInteracting = true;
    }
  }

  @override
  void dispose() {
    _stopAutoPlay();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanDown: (_) => _handleUserInteraction(),
      onTapDown: (_) => _handleUserInteraction(),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            /// Background Container
            Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                color: widget.darkMode
                    ? AppColors.darkGrey
                    : AppColors.lightGrey,
              ),
            ),

            /// Media PageView
            Positioned.fill(
              child: ClipRRect(
                borderRadius: widget.borderRadius,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _mediaItems.length,
                  onPageChanged: (index) {
                    // Stop auto-play when switching to video
                    if (_mediaItems[index].isVideo) {
                      _stopAutoPlay();
                    } else {
                      // Restart auto-play if not on video
                      _initializeAutoPlay();
                    }

                    setState(() => _currentPage = index);
                  },
                  physics: hasMultipleMedia
                      ? const PageScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final mediaItem = _mediaItems[index];

                    if (mediaItem.isVideo) {
                      // Video - Show thumbnail with play icon overlay
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          // Video Thumbnail
                          CachedNetworkImage(
                            imageUrl: mediaItem.thumbnail ?? widget.thumbnail,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            placeholder: (context, url) => Container(
                              color: widget.darkMode
                                  ? AppColors.darkGrey
                                  : AppColors.lightGrey,
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: widget.darkMode
                                  ? AppColors.darkGrey
                                  : AppColors.lightGrey,
                              child: const Icon(
                                Icons.videocam_rounded,
                                color: Colors.white60,
                                size: 40,
                              ),
                            ),
                          ),

                          // Dark overlay for better play icon visibility
                          Container(color: Colors.black.withValues(alpha: 0.2)),

                          // Video Play Icon Overlay - ALWAYS VISIBLE
                          Center(
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),

                          // Video Indicator Badge
                          // Positioned(
                          //   top: 8,
                          //   right: 8,
                          //   child: Container(
                          //     padding: const EdgeInsets.symmetric(
                          //       horizontal: 8,
                          //       vertical: 4,
                          //     ),
                          //     decoration: BoxDecoration(
                          //       color: Colors.black.withValues(alpha: 0.7),
                          //       borderRadius: BorderRadius.circular(12),
                          //     ),
                          //     child: Row(
                          //       children: [
                          //         const Icon(
                          //           Icons.videocam_rounded,
                          //           size: 12,
                          //           color: Colors.white,
                          //         ),
                          //         const SizedBox(width: 4),
                          //         Text(
                          //           // 'Video',
                          //           txt.video,
                          //           style: const TextStyle(
                          //             color: Colors.white,
                          //             fontSize: 10,
                          //             fontWeight: FontWeight.w600,
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                        ],
                      );
                    } else {
                      // Image
                      return CachedNetworkImage(
                        imageUrl: mediaItem.url,
                        fit: BoxFit.cover,
                        memCacheWidth:
                            AppHelperFunctions.getImageQualitySize(), // Dynamic quality
                        width: double.infinity,
                        height: double.infinity,
                        placeholder: (context, url) => Container(
                          color: widget.darkMode
                              ? AppColors.darkGrey
                              : AppColors.lightGrey,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: widget.darkMode
                                  ? Colors.white60
                                  : AppColors.primaryColor,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: widget.darkMode
                              ? AppColors.darkGrey
                              : AppColors.lightGrey,
                          child: Center(
                            child: Icon(
                              Icons.image,
                              color: widget.darkMode
                                  ? Colors.white60
                                  : Colors.grey.shade400,
                              size: 40,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),

            /// Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  gradient: LinearGradient(
                    begin: widget.gradientStart,
                    end: widget.gradientEnd,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.2),
                    ],
                    stops: const [0.0, 0.7, 1.0],
                  ),
                ),
              ),
            ),

            /// Media Type Indicator (Video/Image) - TOP LEFT
            // if (_mediaItems.isNotEmpty && _currentPage < _mediaItems.length)
            //   Positioned(
            //     top: 8,
            //     left: 8,
            //     child: Container(
            //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            //       decoration: BoxDecoration(
            //         color: Colors.black.withValues(alpha: 0.7),
            //         borderRadius: BorderRadius.circular(12),
            //       ),
            //       child: Row(
            //         children: [
            //           Icon(
            //             _mediaItems[_currentPage].isVideo
            //                 ? Icons.videocam_rounded
            //                 : Icons.image_rounded,
            //             size: 12,
            //             color: Colors.white,
            //           ),
            //           const SizedBox(width: 4),
            //           Text(
            //             _mediaItems[_currentPage].isVideo ? 'Video' : 'Image',
            //             style: const TextStyle(
            //               color: Colors.white,
            //               fontSize: 10,
            //               fontWeight: FontWeight.w600,
            //             ),
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),

            /// Page Indicators (if multiple media) - BOTTOM CENTER
            if (hasMultipleMedia && widget.showIndicators)
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _mediaItems.length,
                    (index) => Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ),

            /// Media Counter - BOTTOM RIGHT
            // if (hasMultipleMedia && widget.showImageCount)
            //   Positioned(
            //     bottom: 8,
            //     right: 8,
            //     child: Container(
            //       padding: const EdgeInsets.symmetric(
            //         horizontal: 8,
            //         vertical: 4,
            //       ),
            //       decoration: BoxDecoration(
            //         color: Colors.black.withValues(alpha: 0.7),
            //         borderRadius: BorderRadius.circular(12),
            //       ),
            //       child: Text(
            //         '${_currentPage + 1}/${_mediaItems.length}',
            //         style: const TextStyle(
            //           color: Colors.white,
            //           fontSize: 10,
            //           fontWeight: FontWeight.w600,
            //         ),
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }
}
