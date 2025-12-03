import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Quiz model matching Firestore 'quizzes' collection
class Quiz extends Equatable {
  final String id;
  final String courseId;
  final String moduleId;
  final String title;
  final String? description;
  final int passingScore; // 0-100
  final int? timeLimitMinutes;
  final bool showCorrections;
  final int questionCount;
  final DateTime createdAt;

  const Quiz({
    required this.id,
    required this.courseId,
    required this.moduleId,
    required this.title,
    this.description,
    required this.passingScore,
    this.timeLimitMinutes,
    this.showCorrections = false,
    this.questionCount = 0,
    required this.createdAt,
  });

  factory Quiz.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Quiz(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      moduleId: data['moduleId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      passingScore: data['passingScore'] ?? 70,
      timeLimitMinutes: data['timeLimitMinutes'],
      showCorrections: data['showCorrections'] ?? false,
      questionCount: data['questionCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'moduleId': moduleId,
      'title': title,
      if (description != null) 'description': description,
      'passingScore': passingScore,
      if (timeLimitMinutes != null) 'timeLimitMinutes': timeLimitMinutes,
      'showCorrections': showCorrections,
      'questionCount': questionCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Quiz copyWith({
    String? id,
    String? courseId,
    String? moduleId,
    String? title,
    String? description,
    int? passingScore,
    int? timeLimitMinutes,
    bool? showCorrections,
    int? questionCount,
    DateTime? createdAt,
  }) {
    return Quiz(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      description: description ?? this.description,
      passingScore: passingScore ?? this.passingScore,
      timeLimitMinutes: timeLimitMinutes ?? this.timeLimitMinutes,
      showCorrections: showCorrections ?? this.showCorrections,
      questionCount: questionCount ?? this.questionCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        courseId,
        moduleId,
        title,
        description,
        passingScore,
        timeLimitMinutes,
        showCorrections,
        questionCount,
        createdAt,
      ];
}
