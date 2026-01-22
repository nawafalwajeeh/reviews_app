/// Video quality model to support multiple quality URLs
class VideoQualityModel {
  final String quality; // '360p', '480p', '720p', '1080p', 'auto'
  final String url;
  final int? bitrate; // Optional: for adaptive streaming

  const VideoQualityModel({
    required this.quality,
    required this.url,
    this.bitrate,
  });

  factory VideoQualityModel.fromJson(Map<String, dynamic> json) {
    return VideoQualityModel(
      quality: json['quality'] as String,
      url: json['url'] as String,
      bitrate: json['bitrate'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quality': quality,
      'url': url,
      if (bitrate != null) 'bitrate': bitrate,
    };
  }

  @override
  String toString() => 'VideoQuality($quality: $url)';
}

/// Video model with multiple quality options
class VideoModel {
  final String id;
  final List<VideoQualityModel> qualities;
  final String? thumbnail;
  final Duration? duration;

  const VideoModel({
    required this.id,
    required this.qualities,
    this.thumbnail,
    this.duration,
  });

  /// Get URL for specific quality, fallback to highest available
  String getUrlForQuality(String requestedQuality) {
    // Try to find exact match
    final exactMatch = qualities.firstWhere(
      (q) => q.quality == requestedQuality,
      orElse: () => qualities.first,
    );
    return exactMatch.url;
  }

  /// Get available quality options
  List<String> get availableQualities =>
      qualities.map((q) => q.quality).toList();

  /// Get highest quality URL
  String get highestQualityUrl {
    final sorted = List<VideoQualityModel>.from(qualities)
      ..sort((a, b) {
        final aNum =
            int.tryParse(a.quality.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        final bNum =
            int.tryParse(b.quality.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return bNum.compareTo(aNum);
      });
    return sorted.first.url;
  }

  factory VideoModel.fromJson(Map<String, dynamic> json) {
    return VideoModel(
      id: json['id'] as String,
      qualities: (json['qualities'] as List<dynamic>)
          .map((q) => VideoQualityModel.fromJson(q as Map<String, dynamic>))
          .toList(),
      thumbnail: json['thumbnail'] as String?,
      duration: json['duration'] != null
          ? Duration(seconds: json['duration'] as int)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'qualities': qualities.map((q) => q.toJson()).toList(),
      if (thumbnail != null) 'thumbnail': thumbnail,
      if (duration != null) 'duration': duration!.inSeconds,
    };
  }

  /// Create from single URL (backward compatibility)
  factory VideoModel.fromSingleUrl(String url, {String? id}) {
    return VideoModel(
      id: id ?? url,
      qualities: [VideoQualityModel(quality: 'auto', url: url)],
    );
  }
}
