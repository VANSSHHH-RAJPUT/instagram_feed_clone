import '../models/post.dart';

class PostRepository {
  static const _pageSize = 10;

  final List<String> _images = const [
    'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg',
    'https://images.pexels.com/photos/247932/pexels-photo-247932.jpeg',
    'https://images.pexels.com/photos/196667/pexels-photo-196667.jpeg',
    'https://images.pexels.com/photos/3225517/pexels-photo-3225517.jpeg',
    'https://images.pexels.com/photos/1366919/pexels-photo-1366919.jpeg',
  ];

  final List<String> _usernames = const [
    'vansh.dev',
    'flutter.world',
    'travel.shots',
    'coffee.vibes',
    'mountain.air',
    'urban.lens',
    'sky.hunter',
    'code.diary',
    'minimal.ui',
    'night.owl',
  ];

  final List<String> _captions = const [
    'Golden hour never disappoints ✨',
    'Built something cool with Flutter today 🚀',
    'The mountains are calling 🏔️',
    'Lost in the city lights 🌆',
    'Good coffee, good code ☕',
    'Exploring new places one frame at a time 📸',
    'Clean UI is an art form 🎨',
    'Late night commits hit different 💻',
    'Every pixel matters 🔍',
    'Weekend mode: ON 🌿',
  ];

  Future<List<Post>> fetchPosts({required int page}) async {
    // Required 1.5s latency simulation
    await Future.delayed(const Duration(milliseconds: 1500));

    final List<Post> result = [];
    final startIndex = (page - 1) * _pageSize;

    for (int i = 0; i < _pageSize; i++) {
      final idx = startIndex + i;

      // Every 3rd post is a carousel, rest are single image
      final List<String> imagesForPost =
          idx % 3 == 0 ? _images : [_images[idx % _images.length]];

      result.add(Post(
        id: 'post_$idx',
        userName: _usernames[idx % _usernames.length],
        userAvatarUrl: _images[idx % _images.length],
        location: idx.isEven ? 'New Delhi, India' : 'Haridwar, Uttarakhand',
        imageUrls: imagesForPost,
        likesCount: 1000 + (idx * 37),
        caption: _captions[idx % _captions.length],
        timeAgo: '${(idx % 23) + 1}h ago',
      ));
    }

    return result;
  }
}
