import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Review model matching Firestore 'reviews' collection
class Review extends Equatable {
  final String id;
  final String courseId;
  final String userId;
  final int rating; // 1-5
  final String comment;
  final bool reported;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.courseId,
    required this.userId,
    required this.rating,
    required this.comment,
    this.reported = false,
    required this.createdAt,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Review(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      userId: data['userId'] ?? '',
      rating: data['rating'] ?? 0,
      comment: data['comment'] ?? '',
      reported: data['reported'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'reported': reported,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Review copyWith({
    String? id,
    String? courseId,
    String? userId,
    int? rating,
    String? comment,
    bool? reported,
    DateTime? createdAt,
  }) {
    return Review(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      userId: userId ?? this.userId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      reported: reported ?? this.reported,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, courseId, userId, rating, comment, reported, createdAt];
}
