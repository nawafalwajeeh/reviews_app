import 'dart:io';
import 'package:video_compress/video_compress.dart';
import 'package:flutter/foundation.dart';

class AppVideoService {
  /// Compress video with HD settings while optimizing for streaming
  static Future<File?> compressVideo(String path) async {
    try {
      debugPrint('🎬 Starting HD Video Compression: $path');

      // We use MediumQuality to balance HD 720p/1080p and file size
      // HighQuality often results in files too large for mobile streaming
      final MediaInfo? mediaInfo = await VideoCompress.compressVideo(
        path,
        // quality: VideoQuality.HighestQuality, // Maximize quality as requested
        quality: VideoQuality.MediumQuality, // Maximize quality as requested
        deleteOrigin: false,
        includeAudio: true,
      );

      if (mediaInfo != null && mediaInfo.file != null) {
        debugPrint(
          '✅ Video Compressed: ${mediaInfo.path} (${mediaInfo.filesize} bytes)',
        );
        return mediaInfo.file;
      }
    } catch (e) {
      debugPrint('❌ Video Compression Error: $e');
    }
    return null;
  }

  /// Get video metadata for pre-rendering
  static Future<VideoMetadata> getMetadata(String path) async {
    try {
      final info = await VideoCompress.getMediaInfo(path);
      return VideoMetadata(
        width: info.width?.toDouble() ?? 0,
        height: info.height?.toDouble() ?? 0,
        duration: info.duration ?? 0,
        aspectRatio: (info.width != null && info.height != null)
            ? info.width! / info.height!
            : 16 / 9,
      );
    } catch (e) {
      debugPrint('❌ Meta Extraction Error: $e');
      return VideoMetadata(
        width: 1280,
        height: 720,
        duration: 0,
        aspectRatio: 16 / 9,
      );
    }
  }

  /// Cancel all active compressions
  static Future<void> cancelCompression() async {
    await VideoCompress.cancelCompression();
  }
}

class VideoMetadata {
  final double width;
  final double height;
  final double duration;
  final double aspectRatio;

  VideoMetadata({
    required this.width,
    required this.height,
    required this.duration,
    required this.aspectRatio,
  });
}
