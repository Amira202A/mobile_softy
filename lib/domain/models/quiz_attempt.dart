import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// QuizAttempt model matching Firestore 'quizAttempts' collection
class QuizAttempt extends Equatable {
  final String id;
  final String quizId;
  final String userId;
  final int correctCount;
  final int totalQuestions;
  final double percentageScore;
  final DateTime? startedAt;
  final DateTime? submittedAt;
  final List<QuizAnswer> answers;

  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.userId,
    required this.correctCount,
    required this.totalQuestions,
    required this.percentageScore,
    this.startedAt,
    this.submittedAt,
    this.answers = const [],
  });

  bool get isPassed => percentageScore >= 70; // Default passing score

  factory QuizAttempt.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizAttempt(
      id: doc.id,
      quizId: data['quizId'] ?? '',
      userId: data['userId'] ?? '',
      correctCount: data['correctCount'] ?? 0,
      totalQuestions: data['totalQuestions'] ?? 0,
      percentageScore: (data['percentageScore'] ?? 0).toDouble(),
      startedAt: (data['startedAt'] as Timestamp?)?.toDate(),
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate(),
      answers: (data['answers'] as List<dynamic>?)
              ?.map((a) => QuizAnswer.fromMap(a as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'quizId': quizId,
      'userId': userId,
      'correctCount': correctCount,
      'totalQuestions': totalQuestions,
      'percentageScore': percentageScore,
      if (startedAt != null) 'startedAt': Timestamp.fromDate(startedAt!),
      if (submittedAt != null) 'submittedAt': Timestamp.fromDate(submittedAt!),
      'answers': answers.map((a) => a.toMap()).toList(),
    };
  }

  QuizAttempt copyWith({
    String? id,
    String? quizId,
    String? userId,
    int? correctCount,
    int? totalQuestions,
    double? percentageScore,
    DateTime? startedAt,
    DateTime? submittedAt,
    List<QuizAnswer>? answers,
  }) {
    return QuizAttempt(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      userId: userId ?? this.userId,
      correctCount: correctCount ?? this.correctCount,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      percentageScore: percentageScore ?? this.percentageScore,
      startedAt: startedAt ?? this.startedAt,
      submittedAt: submittedAt ?? this.submittedAt,
      answers: answers ?? this.answers,
    );
  }

  @override
  List<Object?> get props => [
        id,
        quizId,
        userId,
        correctCount,
        totalQuestions,
        percentageScore,
        startedAt,
        submittedAt,
        answers,
      ];
}

/// Individual answer in a quiz attempt
class QuizAnswer extends Equatable {
  final String questionId;
  final dynamic userAnswer;
  final bool isCorrect;

  const QuizAnswer({
    required this.questionId,
    required this.userAnswer,
    required this.isCorrect,
  });

  factory QuizAnswer.fromMap(Map<String, dynamic> map) {
    return QuizAnswer(
      questionId: map['questionId'] ?? '',
      userAnswer: map['userAnswer'],
      isCorrect: map['isCorrect'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questionId': questionId,
      'userAnswer': userAnswer,
      'isCorrect': isCorrect,
    };
  }

  @override
  List<Object?> get props => [questionId, userAnswer, isCorrect];
}
