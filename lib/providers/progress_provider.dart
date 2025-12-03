import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';
import 'auth_provider.dart';

/// Progress repository provider
final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository();
});

/// Course progress provider
final courseProgressProvider = FutureProvider.family<Progress?, String>((ref, courseId) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      final repo = ref.read(progressRepositoryProvider);
      return repo.getCourseProgress(user.uid, courseId);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Stream course progress
final courseProgressStreamProvider = StreamProvider.family<Progress?, String>((ref, courseId) {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      final repo = ref.read(progressRepositoryProvider);
      return repo.streamCourseProgress(user.uid, courseId);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// All progress for user provider
final userProgressProvider = FutureProvider<List<Progress>>((ref) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return [];
      final repo = ref.read(progressRepositoryProvider);
      return repo.getAllProgressForUser(user.uid);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Stream all progress for user
final userProgressStreamProvider = StreamProvider<List<Progress>>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      final repo = ref.read(progressRepositoryProvider);
      return repo.streamProgressForUser(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

/// Progress update notifier
class ProgressNotifier extends StateNotifier<AsyncValue<void>> {
  final ProgressRepository _repo;
  final String _userId;

  ProgressNotifier(this._repo, this._userId) : super(const AsyncValue.data(null));

  Future<void> updateProgress({
    required String courseId,
    String? moduleId,
    required double percentComplete,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.updateProgress(
        userId: _userId,
        courseId: courseId,
        moduleId: moduleId,
        percentComplete: percentComplete,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateLastAccessed(String courseId) async {
    try {
      await _repo.updateLastAccessed(_userId, courseId);
    } catch (_) {
      // Silently fail for last accessed updates
    }
  }
}

/// Progress notifier provider
final progressNotifierProvider = StateNotifierProvider<ProgressNotifier, AsyncValue<void>>((ref) {
  final authState = ref.watch(authStateProvider);
  final repo = ref.read(progressRepositoryProvider);
  
  final userId = authState.when(
    data: (user) => user?.uid ?? '',
    loading: () => '',
    error: (_, __) => '',
  );
  
  return ProgressNotifier(repo, userId);
});
