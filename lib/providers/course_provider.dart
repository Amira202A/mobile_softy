import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';
import 'auth_provider.dart';
import 'payment_provider.dart';

/// Course repository provider
final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository();
});

/// Filter state for courses
class CourseFilters {
  final String? category;
  final String? level;
  final String? type;
  final String? searchQuery;

  const CourseFilters({
    this.category,
    this.level,
    this.type,
    this.searchQuery,
  });

  CourseFilters copyWith({
    String? category,
    String? level,
    String? type,
    String? searchQuery,
  }) {
    return CourseFilters(
      category: category ?? this.category,
      level: level ?? this.level,
      type: type ?? this.type,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  CourseFilters clearCategory() => CourseFilters(
        category: null,
        level: level,
        type: type,
        searchQuery: searchQuery,
      );

  CourseFilters clearLevel() => CourseFilters(
        category: category,
        level: null,
        type: type,
        searchQuery: searchQuery,
      );

  CourseFilters clearType() => CourseFilters(
        category: category,
        level: level,
        type: null,
        searchQuery: searchQuery,
      );

  CourseFilters clearSearch() => CourseFilters(
        category: category,
        level: level,
        type: type,
        searchQuery: null,
      );

  CourseFilters clearAll() => const CourseFilters();

  bool get hasFilters =>
      category != null || level != null || type != null || (searchQuery?.isNotEmpty ?? false);
}

/// Course filters state provider
final courseFiltersProvider = StateProvider<CourseFilters>((ref) {
  return const CourseFilters();
});

/// Published courses provider with filters
final publishedCoursesProvider = FutureProvider<List<Course>>((ref) async {
  final repo = ref.read(courseRepositoryProvider);
  final filters = ref.watch(courseFiltersProvider);
  
  return repo.getPublishedCourses(
    category: filters.category,
    level: filters.level,
    type: filters.type,
    searchQuery: filters.searchQuery,
  );
});

/// Available categories provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final repo = ref.read(courseRepositoryProvider);
  return repo.getCategories();
});

/// Available levels provider
final levelsProvider = Provider<List<String>>((ref) {
  final repo = ref.read(courseRepositoryProvider);
  return repo.getLevels();
});

/// Single course provider
final courseProvider = FutureProvider.family<Course?, String>((ref, courseId) async {
  final repo = ref.read(courseRepositoryProvider);
  return repo.getCourseById(courseId);
});

/// Course stream provider
final courseStreamProvider = StreamProvider.family<Course?, String>((ref, courseId) {
  final repo = ref.read(courseRepositoryProvider);
  return repo.streamCourse(courseId);
});

/// Enrolled courses provider
final enrolledCoursesProvider = FutureProvider<List<Course>>((ref) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return [];
      
      final paymentRepo = ref.read(paymentRepositoryProvider);
      final courseRepo = ref.read(courseRepositoryProvider);
      
      final courseIds = await paymentRepo.getEnrolledCourseIds(user.uid);
      if (courseIds.isEmpty) return [];
      
      return courseRepo.getCoursesByIds(courseIds);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Check if enrolled in a course
final isEnrolledProvider = FutureProvider.family<bool, String>((ref, courseId) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return false;
      final paymentRepo = ref.read(paymentRepositoryProvider);
      return paymentRepo.isEnrolled(user.uid, courseId);
    },
    loading: () => false,
    error: (_, __) => false,
  );
});
