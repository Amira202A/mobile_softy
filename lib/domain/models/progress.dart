import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Progress model matching Firestore 'progress' collection
class Progress extends Equatable {
  final String id;
  final String userId;
  final String courseId;
  final String? moduleId;
  final double percentComplete; // 0-100
  final DateTime? lastAccessedAt;
  final DateTime updatedAt;

  const Progress({
    required this.id,
    required this.userId,
    required this.courseId,
    this.moduleId,
    this.percentComplete = 0,
    this.lastAccessedAt,
    required this.updatedAt,
  });

  bool get isCompleted => percentComplete >= 100;
  bool get hasStarted => percentComplete > 0;

  factory Progress.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Progress(
      id: doc.id,
      userId: data['userId'] ?? '',
      courseId: data['courseId'] ?? '',
      moduleId: data['moduleId'],
      percentComplete: (data['percentComplete'] ?? 0).toDouble(),
      lastAccessedAt: (data['lastAccessedAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'courseId': courseId,
      if (moduleId != null) 'moduleId': moduleId,
      'percentComplete': percentComplete,
      if (lastAccessedAt != null)
        'lastAccessedAt': Timestamp.fromDate(lastAccessedAt!),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Progress copyWith({
    String? id,
    String? userId,
    String? courseId,
    String? moduleId,
    double? percentComplete,
    DateTime? lastAccessedAt,
    DateTime? updatedAt,
  }) {
    return Progress(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      courseId: courseId ?? this.courseId,
      moduleId: moduleId ?? this.moduleId,
      percentComplete: percentComplete ?? this.percentComplete,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        courseId,
        moduleId,
        percentComplete,
        lastAccessedAt,
        updatedAt,
      ];
}
