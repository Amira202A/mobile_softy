import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Progress operations
class ProgressRepository {
  final FirebaseFirestore _firestore;

  ProgressRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _progressRef =>
      _firestore.collection('progress');

  /// Get progress for a user on a course
  Future<Progress?> getCourseProgress(String userId, String courseId) async {
    final snapshot = await _progressRef
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Progress.fromFirestore(snapshot.docs.first);
  }

  /// Get progress for a user on a module
  Future<Progress?> getModuleProgress(String userId, String courseId, String moduleId) async {
    final snapshot = await _progressRef
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId)
        .where('moduleId', isEqualTo: moduleId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Progress.fromFirestore(snapshot.docs.first);
  }

  /// Get all progress records for a user
  Future<List<Progress>> getAllProgressForUser(String userId) async {
    final snapshot = await _progressRef
        .where('userId', isEqualTo: userId)
        .get();
    return snapshot.docs.map((doc) => Progress.fromFirestore(doc)).toList();
  }

  /// Get all course-level progress for a user
  Future<List<Progress>> getCourseProgressForUser(String userId) async {
    final snapshot = await _progressRef
        .where('userId', isEqualTo: userId)
        .where('moduleId', isNull: true)
        .get();
    return snapshot.docs.map((doc) => Progress.fromFirestore(doc)).toList();
  }

  /// Update or create progress
  Future<Progress> updateProgress({
    required String userId,
    required String courseId,
    String? moduleId,
    required double percentComplete,
  }) async {
    // Check if progress exists
    Query<Map<String, dynamic>> query = _progressRef
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId);

    if (moduleId != null) {
      query = query.where('moduleId', isEqualTo: moduleId);
    } else {
      query = query.where('moduleId', isNull: true);
    }

    final existingSnapshot = await query.limit(1).get();
    final now = DateTime.now();

    if (existingSnapshot.docs.isNotEmpty) {
      // Update existing
      final docRef = existingSnapshot.docs.first.reference;
      await docRef.update({
        'percentComplete': percentComplete,
        'lastAccessedAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
      return Progress(
        id: docRef.id,
        userId: userId,
        courseId: courseId,
        moduleId: moduleId,
        percentComplete: percentComplete,
        lastAccessedAt: now,
        updatedAt: now,
      );
    } else {
      // Create new
      final progress = Progress(
        id: '',
        userId: userId,
        courseId: courseId,
        moduleId: moduleId,
        percentComplete: percentComplete,
        lastAccessedAt: now,
        updatedAt: now,
      );
      final docRef = await _progressRef.add(progress.toFirestore());
      return progress.copyWith(id: docRef.id);
    }
  }

  /// Update last accessed time
  Future<void> updateLastAccessed(String userId, String courseId) async {
    final snapshot = await _progressRef
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId)
        .where('moduleId', isNull: true)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      await snapshot.docs.first.reference.update({
        'lastAccessedAt': Timestamp.fromDate(DateTime.now()),
      });
    }
  }

  /// Stream progress for a course
  Stream<Progress?> streamCourseProgress(String userId, String courseId) {
    return _progressRef
        .where('userId', isEqualTo: userId)
        .where('courseId', isEqualTo: courseId)
        .where('moduleId', isNull: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return Progress.fromFirestore(snapshot.docs.first);
    });
  }

  /// Stream all progress for a user
  Stream<List<Progress>> streamProgressForUser(String userId) {
    return _progressRef
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Progress.fromFirestore(doc)).toList());
  }
}
