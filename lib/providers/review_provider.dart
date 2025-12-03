import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';
import 'auth_provider.dart';

/// Review repository provider
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository();
});

/// Reviews for a course provider
final courseReviewsProvider = FutureProvider.family<List<Review>, String>((ref, courseId) async {
  final repo = ref.read(reviewRepositoryProvider);
  return repo.getReviewsForCourse(courseId);
});

/// Stream reviews for a course
final courseReviewsStreamProvider = StreamProvider.family<List<Review>, String>((ref, courseId) {
  final repo = ref.read(reviewRepositoryProvider);
  return repo.streamReviewsForCourse(courseId);
});

/// User's review for a course provider
final userCourseReviewProvider = FutureProvider.family<Review?, String>((ref, courseId) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      final repo = ref.read(reviewRepositoryProvider);
      return repo.getUserReviewForCourse(user.uid, courseId);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Review submission notifier
class ReviewNotifier extends StateNotifier<AsyncValue<void>> {
  final ReviewRepository _repo;
  final String _userId;

  ReviewNotifier(this._repo, this._userId) : super(const AsyncValue.data(null));

  Future<Review?> submitReview({
    required String courseId,
    required int rating,
    required String comment,
  }) async {
    if (_userId.isEmpty) return null;
    
    state = const AsyncValue.loading();
    try {
      final review = await _repo.submitReview(
        courseId: courseId,
        userId: _userId,
        rating: rating,
        comment: comment,
      );
      state = const AsyncValue.data(null);
      return review;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> deleteReview(String reviewId) async {
    state = const AsyncValue.loading();
    try {
      await _repo.deleteReview(reviewId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

/// Review notifier provider
final reviewNotifierProvider = StateNotifierProvider<ReviewNotifier, AsyncValue<void>>((ref) {
  final authState = ref.watch(authStateProvider);
  final repo = ref.read(reviewRepositoryProvider);
  
  final userId = authState.when(
    data: (user) => user?.uid ?? '',
    loading: () => '',
    error: (_, __) => '',
  );
  
  return ReviewNotifier(repo, userId);
});
