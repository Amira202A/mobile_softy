import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Course operations
class CourseRepository {
  final FirebaseFirestore _firestore;

  CourseRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _coursesRef =>
      _firestore.collection('courses');

  /// Get published courses with optional filters
  /// Supports: category, level, type (free/paid), search
  Future<List<Course>> getPublishedCourses({
    String? category,
    String? level,
    String? type,
    String? searchQuery,
    int? limit,
    DocumentSnapshot? startAfter,
  }) async {
    Query<Map<String, dynamic>> query = _coursesRef
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    if (level != null && level.isNotEmpty) {
      query = query.where('level', isEqualTo: level);
    }

    if (type != null && type.isNotEmpty) {
      query = query.where('type', isEqualTo: type);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    List<Course> courses =
        snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();

    // Client-side search filter if searchQuery is provided
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final lowerQuery = searchQuery.toLowerCase();
      courses = courses.where((course) {
        return course.title.toLowerCase().contains(lowerQuery) ||
            course.description.toLowerCase().contains(lowerQuery) ||
            course.teacherName.toLowerCase().contains(lowerQuery) ||
            course.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
      }).toList();
    }

    return courses;
  }

  /// Get a single course by ID
  Future<Course?> getCourseById(String courseId) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return null;
    return Course.fromFirestore(doc);
  }

  /// Get courses by IDs (for enrolled courses)
  Future<List<Course>> getCoursesByIds(List<String> courseIds) async {
    if (courseIds.isEmpty) return [];

    // Firestore 'whereIn' limit is 10, so we need to batch
    final List<Course> courses = [];
    for (var i = 0; i < courseIds.length; i += 10) {
      final batchIds = courseIds.sublist(
        i,
        i + 10 > courseIds.length ? courseIds.length : i + 10,
      );
      final snapshot = await _coursesRef
          .where(FieldPath.documentId, whereIn: batchIds)
          .get();
      courses.addAll(snapshot.docs.map((doc) => Course.fromFirestore(doc)));
    }
    return courses;
  }

  /// Stream a single course for real-time updates
  Stream<Course?> streamCourse(String courseId) {
    return _coursesRef.doc(courseId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Course.fromFirestore(doc);
    });
  }

  /// Get available categories
  Future<List<String>> getCategories() async {
    final snapshot =
        await _coursesRef.where('status', isEqualTo: 'published').get();
    final categories = <String>{};
    for (final doc in snapshot.docs) {
      final category = doc.data()['category'] as String?;
      if (category != null && category.isNotEmpty) {
        categories.add(category);
      }
    }
    return categories.toList()..sort();
  }

  /// Get available levels
  List<String> getLevels() {
    return ['Beginner', 'Intermediate', 'Advanced'];
  }
}
