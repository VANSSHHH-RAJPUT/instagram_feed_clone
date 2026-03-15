class Post {
  final String id;
  final String userName;
  final String userAvatarUrl;
  final String location;
  final List<String> imageUrls;
  final int likesCount;
  final String caption;
  final String timeAgo;
  bool isLiked;
  bool isSaved;

  Post({
    required this.id,
    required this.userName,
    required this.userAvatarUrl,
    required this.location,
    required this.imageUrls,
    required this.likesCount,
    required this.caption,
    required this.timeAgo,
    this.isLiked = false,
    this.isSaved = false,
  });

  Post copyWith({bool? isLiked, bool? isSaved}) {
    return Post(
      id: id,
      userName: userName,
      userAvatarUrl: userAvatarUrl,
      location: location,
      imageUrls: imageUrls,
      likesCount: likesCount,
      caption: caption,
      timeAgo: timeAgo,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
