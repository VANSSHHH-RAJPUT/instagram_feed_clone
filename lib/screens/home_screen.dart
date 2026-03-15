import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../state/feed_controller.dart';
import '../state/theme_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/stories_tray.dart';
import '../widgets/post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final ctrl = context.read<FeedController>();
    if (ctrl.isLoadingMore || !ctrl.hasMore) return;

    // Precise "2 posts away" trigger using actual screen dimensions
    final double approxPostHeight = MediaQuery.of(context).size.width + 180.0;
    final double triggerPoint =
        _scrollController.position.maxScrollExtent - (approxPostHeight * 2);

    if (_scrollController.position.pixels >= triggerPoint) {
      ctrl.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedController>();
    final themeCtrl = context.watch<ThemeController>();

    // AppBar height accounting for status bar / notch
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(62 + statusBarHeight), // ← notch fix
        child: _GlassAppBar(themeCtrl: themeCtrl),
      ),
      body: feed.isInitialLoading
          ? _ShimmerFeed(isDark: themeCtrl.isDark)
          : feed.hasError
              ? _ErrorState(onRetry: feed.loadInitial) // ← error state
              : feed.posts.isEmpty
                  ? _EmptyState(onRetry: feed.loadInitial) // ← empty state
                  : RefreshIndicator(
                      color: AppTheme.gradientMid,
                      backgroundColor: AppTheme.card(context),
                      onRefresh: feed.loadInitial,
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(
                          top: 62 + MediaQuery.of(context).padding.top,
                        ),
                        itemCount: feed.posts.length + 2,
                        itemBuilder: (context, index) {
                          if (index == 0) return const StoriesTray();
                          if (index == feed.posts.length + 1) {
                            return feed.isLoadingMore
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 24),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        color: AppTheme.gradientMid,
                                      ),
                                    ),
                                  )
                                : const SizedBox(height: 60);
                          }
                          // RepaintBoundary isolates each card's render layer
                          // ← prevents neighbor scroll from triggering repaints
                          return RepaintBoundary(
                            child: PostCard(post: feed.posts[index - 1]),
                          );
                        },
                      ),
                    ),
    );
  }
}

// ── Frosted Glass AppBar ────────────────────────────────────────────────────

class _GlassAppBar extends StatelessWidget {
  final ThemeController themeCtrl;
  const _GlassAppBar({required this.themeCtrl});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.glass(context),
            border: Border(
              bottom: BorderSide(
                color: AppTheme.glassBorder(context),
                width: 0.6,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 62,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Gradient Instagram wordmark
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppTheme.igGradient.createShader(bounds),
                      child: const Text(
                        'Instagram',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w800,
                          fontSize: 26,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const Spacer(),

                    // Theme toggle
                    _AppBarBtn(
                      icon: themeCtrl.isDark
                          ? Icons.wb_sunny_outlined
                          : Icons.nightlight_round,
                      onTap: themeCtrl.toggle,
                    ),
                    const SizedBox(width: 8),

                    // Notifications
                    _AppBarBtn(
                      icon: Icons.favorite_border_rounded,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),

                    // Direct Messages
                    _AppBarBtn(
                      icon: Icons.send_outlined,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppBarBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _AppBarBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.glass(context),
          borderRadius: BorderRadius.circular(12),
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

// ── Shimmer Skeleton ────────────────────────────────────────────────────────

class _ShimmerFeed extends StatelessWidget {
  final bool isDark;
  const _ShimmerFeed({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF1A1A28) : const Color(0xFFE4E4EC);
    final highlight =
        isDark ? const Color(0xFF252535) : const Color(0xFFF2F2FA);
    final w = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 62,
      ),
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          itemBuilder: (_, __) => _skeletonPost(context, w),
        ),
      ),
    );
  }

  Widget _skeletonPost(BuildContext context, double w) {
    final r = BorderRadius.circular(16);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header skeleton
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 12,
                    decoration:
                        BoxDecoration(color: Colors.white, borderRadius: r),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: 80,
                    height: 10,
                    decoration:
                        BoxDecoration(color: Colors.white, borderRadius: r),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Image skeleton
          Container(
            width: double.infinity,
            height: w - 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 12),

          // Action icons skeleton
          Row(
            children: [
              _skeletonBtn(),
              const SizedBox(width: 8),
              _skeletonBtn(),
              const SizedBox(width: 8),
              _skeletonBtn(),
            ],
          ),
          const SizedBox(height: 12),

          // Likes skeleton
          Container(
            width: 120,
            height: 11,
            decoration: BoxDecoration(color: Colors.white, borderRadius: r),
          ),
          const SizedBox(height: 6),

          // Caption line 1
          Container(
            width: (w - 56) * 0.85,
            height: 11,
            decoration: BoxDecoration(color: Colors.white, borderRadius: r),
          ),
          const SizedBox(height: 6),

          // Caption line 2
          Container(
            width: (w - 56) * 0.6,
            height: 11,
            decoration: BoxDecoration(color: Colors.white, borderRadius: r),
          ),
          const SizedBox(height: 6),

          // Time skeleton
          Container(
            width: 60,
            height: 9,
            decoration: BoxDecoration(color: Colors.white, borderRadius: r),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _skeletonBtn() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
    );
  }
}

// ── Error State ─────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 56, color: AppTheme.subtext(context)),
            const SizedBox(height: 18),
            Text(
              'No connection',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.text(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your internet and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.subtext(context),
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 13),
                decoration: BoxDecoration(
                  gradient: AppTheme.igGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.gradientMid.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onRetry;
  const _EmptyState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppTheme.igGradient.createShader(bounds),
              child: Icon(
                Icons.photo_library_outlined,
                size: 56,
                color: Colors.white, // color overridden by ShaderMask
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No posts yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.text(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pull down to refresh your feed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.subtext(context),
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 13),
                decoration: BoxDecoration(
                  gradient: AppTheme.igGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.gradientMid.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Text(
                  'Refresh',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
