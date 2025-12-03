import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Review operations
class ReviewRepository {
  final FirebaseFirestore _firestore;

  ReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reviewsRef =>
      _firestore.collection('reviews');

  /// Get reviews for a course
  Future<List<Review>> getReviewsForCourse(String courseId, {int? limit}) async {
    Query<Map<String, dynamic>> query = _reviewsRef
        .where('courseId', isEqualTo: courseId)
        .where('reported', isEqualTo: false)
        .orderBy('createdAt', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => Review.fromFirestore(doc)).toList();
  }

  /// Get user's review for a course
  Future<Review?> getUserReviewForCourse(String userId, String courseId) async {
    final snapshot = await _reviewsRef
        .where('courseId', isEqualTo: courseId)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return Review.fromFirestore(snapshot.docs.first);
  }

  /// Submit a review
  Future<Review> submitReview({
    required String courseId,
    required String userId,
    required int rating,
    required String comment,
  }) async {
    // Check if user already has a review
    final existing = await getUserReviewForCourse(userId, courseId);
    if (existing != null) {
      // Update existing review
      await _reviewsRef.doc(existing.id).update({
        'rating': rating,
        'comment': comment,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });
      return existing.copyWith(
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );
    }

    // Create new review
    final review = Review(
      id: '',
      courseId: courseId,
      userId: userId,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    final docRef = await _reviewsRef.add(review.toFirestore());
    return review.copyWith(id: docRef.id);
  }

  /// Delete a review
  Future<void> deleteReview(String reviewId) async {
    await _reviewsRef.doc(reviewId).delete();
  }

  /// Stream reviews for a course
  Stream<List<Review>> streamReviewsForCourse(String courseId) {
    return _reviewsRef
        .where('courseId', isEqualTo: courseId)
        .where('reported', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Review.fromFirestore(doc)).toList());
  }
}
