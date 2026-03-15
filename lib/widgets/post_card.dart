import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pinch_zoom_release_unzoom/pinch_zoom_release_unzoom.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../state/feed_controller.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PostCard
// ─────────────────────────────────────────────────────────────────────────────

class PostCard extends StatefulWidget {
  final Post post;
  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  int _currentPage = 0;
  bool _isPinching = false; // ← lifted up from _ZoomableImage

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1A1A2E),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0x44FFFFFF), width: 0.8),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<FeedController>();
    final post = ctrl.posts.firstWhere(
      (p) => p.id == widget.post.id,
      orElse: () => widget.post,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      decoration: BoxDecoration(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border(context), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.35 : 0.07,
            ),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PostHeader(post: post),
            _PostMedia(
              post: post,
              currentPage: _currentPage,
              isPinching: _isPinching, // ← passed down to control PageView
              onPageChanged: (i) => setState(() => _currentPage = i),
              onPinchChanged: (value) => setState(() => _isPinching = value),
            ),
            _PostActions(
              post: post,
              onCommentTap: () => _showSnack('Comments — coming soon 💬'),
              onShareTap: () => _showSnack('Share — coming soon 🚀'),
            ),
            _PostFooter(post: post),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Header
// ─────────────────────────────────────────────────────────────────────────────

class _PostHeader extends StatelessWidget {
  final Post post;
  const _PostHeader({required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Row(
        children: [
          // Gradient ring avatar
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.igGradient,
            ),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.transparent,
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: post.userAvatarUrl,
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(color: AppTheme.border(context)),
                  errorWidget: (_, __, ___) => Icon(
                    Icons.person,
                    color: AppTheme.subtext(context),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.userName,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppTheme.text(context),
                  ),
                ),
                if (post.location.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 10,
                        color: AppTheme.gradientMid,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        post.location,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.subtext(context),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // More options button
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppTheme.glass(context),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: AppTheme.glassBorder(context),
                width: 0.8,
              ),
            ),
            child: Icon(
              Icons.more_horiz,
              size: 18,
              color: AppTheme.text(context),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Media — isPinching controls PageView scroll blocking
// ─────────────────────────────────────────────────────────────────────────────

class _PostMedia extends StatelessWidget {
  final Post post;
  final int currentPage;
  final bool isPinching;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<bool> onPinchChanged;

  const _PostMedia({
    required this.post,
    required this.currentPage,
    required this.isPinching,
    required this.onPageChanged,
    required this.onPinchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isCarousel = post.imageUrls.length > 1;

    Widget media;
    if (isCarousel) {
      media = PageView.builder(
        // KEY FIX: disable PageView scroll while pinching so zoom wins
        physics: isPinching
            ? const NeverScrollableScrollPhysics()
            : const ClampingScrollPhysics(),
        itemCount: post.imageUrls.length,
        onPageChanged: onPageChanged,
        itemBuilder: (_, i) => _ZoomableImage(
          url: post.imageUrls[i],
          onPinchChanged: onPinchChanged,
        ),
      );
    } else {
      media = _ZoomableImage(
        url: post.imageUrls.first,
        onPinchChanged: onPinchChanged,
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        AspectRatio(aspectRatio: 1, child: media),

        // Animated pill dot indicator
        if (isCarousel)
          Positioned(
            bottom: 12,
            child: _GlassDotIndicator(
              count: post.imageUrls.length,
              current: currentPage,
            ),
          ),

        // Page counter badge e.g. "2/5"
        if (isCarousel)
          Positioned(
            top: 12,
            right: 12,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    '${currentPage + 1}/${post.imageUrls.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Glass Dot Indicator
// ─────────────────────────────────────────────────────────────────────────────

class _GlassDotIndicator extends StatelessWidget {
  final int count;
  final int current;
  const _GlassDotIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.28),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(count, (i) {
              final isActive = i == current;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: isActive ? AppTheme.igGradient : null,
                  color: isActive ? null : Colors.white.withOpacity(0.45),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Zoomable Image — fixed gesture competition with ListView + PageView
// ─────────────────────────────────────────────────────────────────────────────

class _ZoomableImage extends StatefulWidget {
  final String url;
  final ValueChanged<bool> onPinchChanged;

  const _ZoomableImage({
    required this.url,
    required this.onPinchChanged,
  });

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  bool _isPinching = false;

  void _setPinching(bool value) {
    if (_isPinching == value) return;
    setState(() => _isPinching = value);
    widget.onPinchChanged(value); // notify PostCard to block PageView scroll
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      // Block parent ListView scroll while pinching
      onNotification: (_) => _isPinching,
      child: PinchZoomReleaseUnzoomWidget(
        maxScale: 4,
        minScale: 0.8, // ← lowered: easier to start pinch
        resetDuration: const Duration(milliseconds: 200),
        clipBehavior: Clip.none,
        useOverlay: true,
        overlayColor: Colors.black,
        maxOverlayOpacity: 0.6,
        twoFingersOn: () => _setPinching(true),
        twoFingersOff: () => Future.delayed(
          const Duration(milliseconds: 200),
          () {
            if (mounted) _setPinching(false);
          },
        ),
        child: CachedNetworkImage(
          imageUrl: widget.url,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          placeholder: (_, __) => Container(color: AppTheme.border(context)),
          errorWidget: (_, __, ___) => Container(
            color: AppTheme.border(context),
            child: Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: AppTheme.subtext(context),
                size: 36,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Actions
// ─────────────────────────────────────────────────────────────────────────────

class _PostActions extends StatelessWidget {
  final Post post;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  const _PostActions({
    required this.post,
    required this.onCommentTap,
    required this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<FeedController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Row(
        children: [
          _AnimatedLikeButton(
            isLiked: post.isLiked,
            onTap: () => ctrl.toggleLike(post.id),
          ),
          const SizedBox(width: 6),
          _GlassActionBtn(
            icon: Icons.mode_comment_outlined,
            onTap: onCommentTap,
          ),
          const SizedBox(width: 6),
          _GlassActionBtn(
            icon: Icons.send_outlined,
            onTap: onShareTap,
          ),
          const Spacer(),
          _SaveButton(
            isSaved: post.isSaved,
            onTap: () => ctrl.toggleSave(post.id),
          ),
        ],
      ),
    );
  }
}

class _GlassActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassActionBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.glass(context),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: AppTheme.glassBorder(context),
            width: 0.8,
          ),
        ),
        child: Icon(icon, size: 20, color: AppTheme.text(context)),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final bool isSaved;
  final VoidCallback onTap;
  const _SaveButton({required this.isSaved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSaved
              ? AppTheme.gradientMid.withOpacity(0.15)
              : AppTheme.glass(context),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: isSaved
                ? AppTheme.gradientMid.withOpacity(0.5)
                : AppTheme.glassBorder(context),
            width: 0.8,
          ),
        ),
        child: Icon(
          isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          size: 20,
          color: isSaved ? AppTheme.gradientMid : AppTheme.text(context),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Like Button
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedLikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;
  const _AnimatedLikeButton({required this.isLiked, required this.onTap});

  @override
  State<_AnimatedLikeButton> createState() => _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends State<_AnimatedLikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  late final Animation<double> _scale =
      Tween<double>(begin: 1.0, end: 1.5).animate(
    CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
  );

  void _handleTap() {
    _ctrl.forward().then((_) => _ctrl.reverse());
    widget.onTap();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: widget.isLiked
                ? Colors.red.withOpacity(0.15)
                : AppTheme.glass(context),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: widget.isLiked
                  ? Colors.red.withOpacity(0.5)
                  : AppTheme.glassBorder(context),
              width: 0.8,
            ),
          ),
          child: Icon(
            widget.isLiked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 20,
            color: widget.isLiked ? Colors.red : AppTheme.text(context),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Post Footer
// ─────────────────────────────────────────────────────────────────────────────

class _PostFooter extends StatelessWidget {
  final Post post;
  const _PostFooter({required this.post});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                height: 22,
                child: Stack(
                  children: List.generate(
                    3,
                    (i) => Positioned(
                      left: i * 13.0,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: [
                            AppTheme.gradientStart,
                            AppTheme.gradientMid,
                            AppTheme.gradientEnd,
                          ][i],
                          border: Border.all(
                            color: AppTheme.card(context),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Liked by ',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.subtext(context),
                ),
              ),
              Text(
                '${post.likesCount + (post.isLiked ? 1 : 0)} others',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.text(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 13.5,
                color: AppTheme.text(context),
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: post.userName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: '  '),
                TextSpan(text: post.caption),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            post.timeAgo,
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.subtext(context),
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
