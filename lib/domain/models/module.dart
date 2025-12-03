import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Module model matching Firestore 'modules' collection
class Module extends Equatable {
  final String id;
  final String courseId;
  final String title;
  final String? description;
  final String? videoUrl;
  final int durationMinutes;
  final int order;
  final DateTime createdAt;

  const Module({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    this.videoUrl,
    this.durationMinutes = 0,
    required this.order,
    required this.createdAt,
  });

  factory Module.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Module(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      videoUrl: data['videoUrl'],
      durationMinutes: data['durationMinutes'] ?? 0,
      order: data['order'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'title': title,
      if (description != null) 'description': description,
      if (videoUrl != null) 'videoUrl': videoUrl,
      'durationMinutes': durationMinutes,
      'order': order,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Module copyWith({
    String? id,
    String? courseId,
    String? title,
    String? description,
    String? videoUrl,
    int? durationMinutes,
    int? order,
    DateTime? createdAt,
  }) {
    return Module(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        courseId,
        title,
        description,
        videoUrl,
        durationMinutes,
        order,
        createdAt
      ];
}
