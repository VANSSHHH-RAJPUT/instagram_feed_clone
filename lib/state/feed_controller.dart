import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/post_repository.dart';

class FeedController extends ChangeNotifier {
  final PostRepository _repository;
  FeedController(this._repository);

  final List<Post> _posts = [];
  List<Post> get posts => List.unmodifiable(_posts);

  bool isInitialLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  bool hasError = false; // ← NEW: tracks network/fetch failure
  int _currentPage = 1;

  Future<void> loadInitial() async {
    if (isInitialLoading) return;
    isInitialLoading = true;
    hasError = false;
    notifyListeners();
    try {
      final fetched = await _repository.fetchPosts(page: 1);
      _posts
        ..clear()
        ..addAll(fetched);
      _currentPage = 1;
      hasMore = fetched.isNotEmpty;
    } catch (_) {
      hasError = true; // ← catches any network or parse error
    } finally {
      isInitialLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    notifyListeners();
    try {
      final nextPage = _currentPage + 1;
      final fetched = await _repository.fetchPosts(page: nextPage);
      if (fetched.isEmpty) {
        hasMore = false;
      } else {
        _posts.addAll(fetched);
        _currentPage = nextPage;
      }
    } catch (_) {
      // Silently fail on pagination — user can scroll up and back down to retry
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  void toggleLike(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(isLiked: !_posts[index].isLiked);
    notifyListeners();
  }

  void toggleSave(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    _posts[index] = _posts[index].copyWith(isSaved: !_posts[index].isSaved);
    notifyListeners();
  }
}
