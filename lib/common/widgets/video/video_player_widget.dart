import 'dart:async';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:reviews_app/features/review/models/video_model.dart';
import 'package:reviews_app/localization/app_localizations.dart' show txt;
import 'package:video_player/video_player.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool looping;
  final BoxFit fit;
  final double bottomPadding;
  final bool showCustomControls;
  final bool controlsVisible;
  final bool showPlayPauseButton;
  final bool persistentControls;
  final List<VideoQualityModel>? qualities;
  final VoidCallback? onTap;

  const VideoPlayerWidget({
    super.key,
    required this.videoUrl,
    this.autoPlay = false,
    this.looping = false,
    this.fit = BoxFit.contain,
    this.bottomPadding = 0,
    this.showCustomControls = true,
    this.controlsVisible = true,
    this.showPlayPauseButton = true,
    this.persistentControls = false,
    this.qualities,
    this.onTap,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  double _volume = 1.0;
  bool _isMuted = false;
  String? _errorMessage;
  bool _hasError = false;

  // Settings State
  double _playbackSpeed = 1.0;
  String _currentQuality = 'Auto';
  final List<double> _speedOptions = [0.5, 1.0, 1.5, 2.0];
  List<String> _qualityOptions = ['Auto', '1080p', '720p', '480p'];
  bool _isChangingQuality = false;

  // Feedback UI state
  bool _showVolumeHUD = false;
  Timer? _volumeTimer;
  bool _showPlayPauseIcon = false;
  Timer? _playPauseTimer;
  bool _showSeekFeedback = false;
  bool _isForwardSeek = true;
  Timer? _seekTimer;

  String? _loadingUrl;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer({
    String? specificUrl,
    bool maintainsPosition = false,
  }) async {
    final String currentUrl = specificUrl ?? widget.videoUrl;
    _loadingUrl = currentUrl;

    if (mounted) {
      setState(() {
        _hasError = false;
        _errorMessage = null;
        _chewieController = null;
      });
    }

    if (_videoPlayerController != null) {
      _videoPlayerController!.removeListener(_onControllerUpdate);
      _videoPlayerController!.dispose().catchError(
        (e) => debugPrint("Error disposing old controller: $e"),
      );
      _videoPlayerController = null;
    }

    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(currentUrl),
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
          allowBackgroundPlayback: false,
        ),
      );

      _videoPlayerController!.addListener(_onControllerUpdate);

      await _videoPlayerController!.initialize().timeout(
        const Duration(seconds: 35),
      );

      if (_loadingUrl != currentUrl) return;
      if (!mounted) return;

      if (_videoPlayerController!.value.hasError) {
        throw Exception(
          _videoPlayerController!.value.errorDescription ??
              txt.unknownVideoError,
        );
      }

      if (mounted) {
        setState(() {
          if (widget.qualities != null && widget.qualities!.isNotEmpty) {
            _qualityOptions = [
              'Auto',
              ...widget.qualities!.map((q) => q.quality),
            ];
          }

          _chewieController = ChewieController(
            videoPlayerController: _videoPlayerController!,
            autoPlay: maintainsPosition ? true : widget.autoPlay,
            looping: widget.looping,
            showControls: false,
            aspectRatio: _videoPlayerController!.value.aspectRatio,
            autoInitialize: true,
            showOptions: false,
            allowPlaybackSpeedChanging: false,
            allowFullScreen: false,
            placeholder: Container(color: Colors.black),
            hideControlsTimer: const Duration(seconds: 1),
          );

          if (maintainsPosition) {
            _videoPlayerController!.setPlaybackSpeed(_playbackSpeed);
          }
        });
      }
    } catch (e) {
      if (_loadingUrl == currentUrl) {
        debugPrint("Error initializing video player: $e");
        String errorMsg = e.toString();
        if (e is TimeoutException) errorMsg = txt.invalidVideoSource;

        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = errorMsg;
          });
        }
      }
    } finally {
      _isChangingQuality = false;
    }
  }

  void _onControllerUpdate() {
    if (!mounted) return;
    // Just to trigger a repaint for the progress if we weren't using Listenables
    // But since we are using Listenables, we can keep this light.
  }

  void _togglePlayPause() {
    if (_videoPlayerController == null ||
        !_videoPlayerController!.value.isInitialized) {
      return;
    }

    if (_videoPlayerController!.value.isPlaying) {
      _videoPlayerController!.pause();
    } else {
      _videoPlayerController!.play();
    }

    setState(() {
      _showPlayPauseIcon = true;
    });

    _playPauseTimer?.cancel();
    _playPauseTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showPlayPauseIcon = false);
    });
  }

  void _seek(bool forward) {
    if (_videoPlayerController == null ||
        !_videoPlayerController!.value.isInitialized) {
      return;
    }

    final currentPosition = _videoPlayerController!.value.position;
    final newPosition = forward
        ? currentPosition + const Duration(seconds: 10)
        : currentPosition - const Duration(seconds: 10);

    _videoPlayerController!.seekTo(newPosition);

    setState(() {
      _showSeekFeedback = true;
      _isForwardSeek = forward;
    });

    _seekTimer?.cancel();
    _seekTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showSeekFeedback = false);
    });
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _videoPlayerController?.setVolume(_isMuted ? 0 : _volume);
      _showVolumeHUD = true;
    });
    _resetVolumeTimer();
  }

  void _incrementVolume() {
    setState(() {
      _isMuted = false;
      _volume = (_volume + 0.1).clamp(0.0, 1.0);
      _videoPlayerController?.setVolume(_volume);
      _showVolumeHUD = true;
    });
    _resetVolumeTimer();
  }

  void _decrementVolume() {
    setState(() {
      _volume = (_volume - 0.1).clamp(0.0, 1.0);
      if (_volume <= 0) _isMuted = true;
      _videoPlayerController?.setVolume(_volume);
      _showVolumeHUD = true;
    });
    _resetVolumeTimer();
  }

  void _resetVolumeTimer() {
    _volumeTimer?.cancel();
    _volumeTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showVolumeHUD = false);
    });
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      return "${duration.inHours}:${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}";
    }
    return "${duration.inMinutes.remainder(60)}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _volumeTimer?.cancel();
    _playPauseTimer?.cancel();
    _seekTimer?.cancel();
    _videoPlayerController?.removeListener(_onControllerUpdate);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return _buildErrorState();
    if (_videoPlayerController == null ||
        !_videoPlayerController!.value.isInitialized) {
      return _buildLoadingState();
    }

    return Container(
      color: Colors.black,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // 1. Stable Video Surface
          Positioned.fill(
            child: FittedBox(
              fit: widget.fit,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _videoPlayerController!.value.size.width,
                height: _videoPlayerController!.value.size.height,
                child: VideoPlayer(_videoPlayerController!),
              ),
            ),
          ),

          // 2. Interaction Layer (Double Tap to Seek)
          Positioned.fill(
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTap,
                    onDoubleTap: () => _seek(false),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTap,
                    onDoubleTap: () => _seek(true),
                  ),
                ),
              ],
            ),
          ),

          // 3. Central Feedback & Buffering Overlay
          ValueListenableBuilder(
            valueListenable: _videoPlayerController!,
            builder: (context, value, child) {
              if (value.isBuffering) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                    strokeWidth: 2,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          _buildFeedbackOverlays(),

          // 4. Premium Control Overlay
          if (widget.showCustomControls) _buildControlOverlay(),

          // 5. Volume HUD
          if (_showVolumeHUD) _buildVolumeHUD(),
        ],
      ),
    );
  }

  Widget _buildControlOverlay() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: widget.bottomPadding,
      child: AnimatedOpacity(
        opacity: widget.controlsVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: IgnorePointer(
          ignoring: !widget.controlsVisible,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.8),
                  Colors.transparent,
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Control Buttons
                _buildControlButtonsRow(),
                const SizedBox(height: 16),
                // Progress Bar
                _buildProgressSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlButtonsRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 250;
        final isExtremeNarrow = constraints.maxWidth < 180;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isExtremeNarrow) ...[
              _buildControlButton(
                icon: Iconsax.volume_low_1,
                onPressed: _decrementVolume,
              ),
              SizedBox(width: isNarrow ? 4 : 8),
            ],
            _buildControlButton(
              icon: _isMuted || _volume == 0
                  ? Iconsax.volume_cross
                  : Iconsax.volume_high,
              onPressed: _toggleMute,
            ),
            if (widget.showPlayPauseButton) ...[
              SizedBox(width: isNarrow ? 12 : 24),
              _buildPlayPauseButton(isNarrow),
              SizedBox(width: isNarrow ? 12 : 24),
            ],
            _buildControlButton(
              icon: Iconsax.volume_high,
              onPressed: _incrementVolume,
            ),
            if (!isExtremeNarrow) ...[
              SizedBox(width: isNarrow ? 4 : 8),
              _buildControlButton(
                icon: Iconsax.setting_2,
                onPressed: _showSettingsModal,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPlayPauseButton(bool isNarrow) {
    return ValueListenableBuilder(
      valueListenable: _videoPlayerController!,
      builder: (context, value, child) {
        final isHD =
            _currentQuality != 'Auto' &&
            _currentQuality.toLowerCase().contains('p');

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: InkWell(
                onTap: _togglePlayPause,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: EdgeInsets.all(isNarrow ? 8 : 12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    value.isPlaying ? Iconsax.pause : Iconsax.play,
                    color: Colors.white,
                    size: isNarrow ? 20 : 26,
                  ),
                ),
              ),
            ),
            if (isHD)
              Positioned(
                top: -8,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: const Text(
                    'HD',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildProgressSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hideLabels = constraints.maxWidth < 150;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!hideLabels)
              ValueListenableBuilder(
                valueListenable: _videoPlayerController!,
                builder: (context, value, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_formatDuration(value.position), style: _labelStyle),
                      Text(
                        _formatDuration(value.duration),
                        style: _labelStyle.copyWith(color: Colors.white70),
                      ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 4),
            SizedBox(
              height: 20,
              width: constraints.maxWidth,
              child: VideoProgressIndicator(
                _videoPlayerController!,
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                colors: VideoProgressColors(
                  playedColor: AppColors.primaryColor,
                  bufferedColor: Colors.white.withValues(alpha: 0.3),
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeedbackOverlays() {
    return IgnorePointer(
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_showSeekFeedback)
              _buildCircleFeedback(
                icon: _isForwardSeek
                    ? Iconsax.forward_10_seconds
                    : Iconsax.backward_10_seconds,
                label: _isForwardSeek ? "+10s" : "-10s",
              ),
            if (_showPlayPauseIcon && !_showSeekFeedback)
              ValueListenableBuilder(
                valueListenable: _videoPlayerController!,
                builder: (context, value, child) {
                  return AnimatedOpacity(
                    opacity: _showPlayPauseIcon ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: _buildCircleFeedback(
                      icon: value.isPlaying ? Iconsax.play : Iconsax.pause,
                      size: 50,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleFeedback({
    required IconData icon,
    String? label,
    double size = 40,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black45,
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: size),
            if (label != null) ...[
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVolumeHUD() {
    return IgnorePointer(
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isMuted ? Iconsax.volume_cross : Iconsax.volume_high,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(width: 15),
              Text(
                _isMuted ? txt.muted : '${(_volume * 100).toInt()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildErrorState() => Container(
    color: Colors.black,
    padding: const EdgeInsets.all(20),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Iconsax.danger, color: Colors.white, size: 50),
          const SizedBox(height: 15),
          Text(
            txt.failedToLoadVideo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _initializePlayer(),
            child: Text(txt.retryLoading),
          ),
        ],
      ),
    ),
  );

  Widget _buildLoadingState() => Container(
    color: Colors.black,
    child: const Center(
      child: CircularProgressIndicator(color: AppColors.primaryColor),
    ),
  );

  final _labelStyle = const TextStyle(
    color: Colors.white,
    fontSize: 11,
    fontWeight: FontWeight.w600,
  );

  void _showSettingsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildModalItem(
              Iconsax.timer_1,
              txt.playbackSpeed,
              '${_playbackSpeed}x',
              () {
                Navigator.pop(context);
                _showSelectionModal(
                  txt.playbackSpeed,
                  _speedOptions.map((e) => '${e}x').toList(),
                  '${_playbackSpeed}x',
                  (val) {
                    setState(() {
                      _playbackSpeed = double.parse(val.replaceAll('x', ''));
                      _videoPlayerController?.setPlaybackSpeed(_playbackSpeed);
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            _buildModalItem(
              Iconsax.video_circle,
              txt.quality,
              _currentQuality,
              () {
                Navigator.pop(context);
                _showSelectionModal(
                  txt.quality,
                  _qualityOptions,
                  _currentQuality,
                  (val) => _changeQuality(val),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _changeQuality(String quality) {
    if (_isChangingQuality || _currentQuality == quality) return;
    String? newUrl = quality == 'Auto'
        ? widget.videoUrl
        : widget.qualities?.firstWhere((q) => q.quality == quality).url;

    final currentPosition = _videoPlayerController!.value.position;
    final wasPlaying = _videoPlayerController!.value.isPlaying;

    setState(() {
      _isChangingQuality = true;
      _currentQuality = quality;
    });
    _initializePlayer(specificUrl: newUrl, maintainsPosition: true).then((_) {
      if (mounted) {
        _videoPlayerController?.seekTo(currentPosition);
        if (wasPlaying) _videoPlayerController?.play();
      }
    });
  }

  Widget _buildModalItem(
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: Text(
        value,
        style: TextStyle(
          color: AppColors.primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: onTap,
      tileColor: Colors.white10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  void _showSelectionModal(
    String title,
    List<String> options,
    String selected,
    Function(String) onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...options.map(
              (o) => ListTile(
                title: Text(
                  o,
                  style: TextStyle(
                    color: o == selected
                        ? AppColors.primaryColor
                        : Colors.white,
                  ),
                ),
                trailing: o == selected
                    ? const Icon(Icons.check, color: AppColors.primaryColor)
                    : null,
                onTap: () {
                  onSelected(o);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
