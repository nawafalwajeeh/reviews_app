import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String title; // Custom post title
  final String content;
  final List<String> images;
  final List<String> videos;
  final double? rating;
  final List<String> categories;
  final String? placeId; // Optional place reference
  final String? placeName; // Optional place reference
  final bool recommendToFriends;
  final bool anonymous;
  final int likeCount;
  final int commentCount;
  final int repliesCount; // Total nested replies count
  final int shareCount;
  final List<String> likedBy;
  final List<String> savedBy;
  final int viewCount; // Added viewCount
  final bool isHidden;
  final int reportCount;

  // Admin visibility control
  final bool? isVisibleToUsers;
  final String? hiddenBy;
  final DateTime? hiddenAt;

  final DateTime timestamp;
  final bool isFeatured;

  int get readTime => (content.split(' ').length / 200).ceil().clamp(1, 60);

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.title,
    required this.content,
    this.images = const [],
    this.videos = const [],
    this.rating,
    this.categories = const [],
    this.placeId,
    this.placeName,
    this.recommendToFriends = false,
    this.anonymous = false,
    this.likeCount = 0,
    this.commentCount = 0,
    this.repliesCount = 0,
    this.shareCount = 0,
    this.likedBy = const [],
    this.savedBy = const [],
    this.viewCount = 0,
    this.isHidden = false,
    this.reportCount = 0,
    this.isVisibleToUsers = true,
    this.hiddenBy,
    this.hiddenAt,
    required this.timestamp,
    this.isFeatured = false,
  });

  // Factory constructor from Firestore
  factory PostModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return PostModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userAvatar: data['userAvatar'] ?? '',
      title: data['title'] ?? 'Untitled Post',
      content: data['content'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      videos: List<String>.from(data['videos'] ?? []),
      rating: (data['rating'] as num?)?.toDouble(),
      categories: List<String>.from(data['categories'] ?? []),
      placeId: data['placeId'],
      placeName: data['placeName'],
      recommendToFriends: data['recommendToFriends'] ?? false,
      anonymous: data['anonymous'] ?? false,
      likeCount: data['likeCount'] ?? 0,
      commentCount: data['commentCount'] ?? 0,
      repliesCount: data['repliesCount'] ?? 0,
      shareCount: data['shareCount'] ?? 0,
      likedBy: List<String>.from(data['likedBy'] ?? []),
      savedBy: List<String>.from(data['savedBy'] ?? []),
      viewCount: data['viewCount'] ?? 0,

      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isFeatured: data['isFeatured'] ?? false,
      isHidden: data['isHidden'] ?? false,
      reportCount: (data['reportCount'] ?? 0).toInt(),
      isVisibleToUsers: data['IsVisibleToUsers'] ?? true,
      hiddenBy: data['HiddenBy'],
      hiddenAt: data['HiddenAt'] != null
          ? (data['HiddenAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'title': title,
      'content': content,
      'images': images,
      'videos': videos,
      'rating': rating,
      'categories': categories,
      'placeId': placeId,
      'placeName': placeName,
      'recommendToFriends': recommendToFriends,
      'anonymous': anonymous,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'repliesCount': repliesCount,
      'shareCount': shareCount,
      'likedBy': likedBy,
      'savedBy': savedBy,
      'viewCount': viewCount,

      'timestamp': Timestamp.fromDate(timestamp),
      'isFeatured': isFeatured,
      'isHidden': isHidden,
      'reportCount': reportCount,
      'IsVisibleToUsers': isVisibleToUsers,
      'HiddenBy': hiddenBy,
      'HiddenAt': hiddenAt != null ? Timestamp.fromDate(hiddenAt!) : null,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  PostModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? title,
    String? content,
    List<String>? images,
    List<String>? videos,
    double? rating,
    List<String>? categories,
    String? placeId,
    String? placeName,
    bool? recommendToFriends,
    bool? anonymous,
    int? likeCount,
    int? commentCount,
    int? repliesCount,
    int? shareCount,
    List<String>? likedBy,
    List<String>? savedBy,
    int? viewCount,
    DateTime? timestamp,
    bool? isFeatured,
    bool? isHidden,
    int? reportCount,
    bool? isVisibleToUsers,
    String? hiddenBy,
    DateTime? hiddenAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      title: title ?? this.title,
      content: content ?? this.content,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      rating: rating ?? this.rating,
      categories: categories ?? this.categories,
      placeId: placeId ?? this.placeId,
      placeName: placeName ?? this.placeName,
      recommendToFriends: recommendToFriends ?? this.recommendToFriends,
      anonymous: anonymous ?? this.anonymous,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      repliesCount: repliesCount ?? this.repliesCount,
      shareCount: shareCount ?? this.shareCount,
      likedBy: likedBy ?? this.likedBy,
      savedBy: savedBy ?? this.savedBy,
      viewCount: viewCount ?? this.viewCount,
      timestamp: timestamp ?? this.timestamp,
      isFeatured: isFeatured ?? this.isFeatured,
      isHidden: isHidden ?? this.isHidden,
      reportCount: reportCount ?? this.reportCount,
      isVisibleToUsers: isVisibleToUsers ?? this.isVisibleToUsers,
      hiddenBy: hiddenBy ?? this.hiddenBy,
      hiddenAt: hiddenAt ?? this.hiddenAt,
    );
  }

  // For empty state
  static PostModel empty() => PostModel(
    id: '',
    userId: '',
    userName: '',
    userAvatar: '',
    title: '',
    content: '',
    timestamp: DateTime.now(),
  );
}
