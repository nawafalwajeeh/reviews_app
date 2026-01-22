/// Creator stats model
class CreatorStats {
  final int followers;
  final int following;
  final int places;
  final int posts;
  final double averageRating;
  final int totalViews;
  final int totalLikes;
  final int totalComments;

  CreatorStats({
    this.followers = 0,
    this.following = 0,
    this.places = 0,
    this.posts = 0,
    this.averageRating = 0.0,
    this.totalViews = 0,
    this.totalLikes = 0,
    this.totalComments = 0,
  });

  CreatorStats copyWith({
    int? followers,
    int? following,
    int? places,
    int? posts,
    double? averageRating,
    int? totalViews,
    int? totalLikes,
    int? totalComments,
  }) {
    return CreatorStats(
      followers: followers ?? this.followers,
      following: following ?? this.following,
      places: places ?? this.places,
      posts: posts ?? this.posts,
      averageRating: averageRating ?? this.averageRating,
      totalViews: totalViews ?? this.totalViews,
      totalLikes: totalLikes ?? this.totalLikes,
      totalComments: totalComments ?? this.totalComments,
    );
  }
}
