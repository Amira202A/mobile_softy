import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// QuizQuestion model matching Firestore 'quizQuestions' collection
class QuizQuestion extends Equatable {
  final String id;
  final String quizId;
  final String type; // "mcq" | "true_false" | "short"
  final String prompt;
  final List<String> options; // for mcq
  final dynamic correctAnswer; // String, bool, or index depending on type
  final int points;
  final String? explanation;

  const QuizQuestion({
    required this.id,
    required this.quizId,
    required this.type,
    required this.prompt,
    this.options = const [],
    required this.correctAnswer,
    required this.points,
    this.explanation,
  });

  bool get isMcq => type == 'mcq';
  bool get isTrueFalse => type == 'true_false';
  bool get isShort => type == 'short';

  /// Check if the given answer is correct
  bool isAnswerCorrect(dynamic answer) {
    if (isMcq) {
      // For MCQ, correctAnswer is an index or the correct option string
      if (correctAnswer is int) {
        return answer == correctAnswer;
      }
      return answer.toString().toLowerCase() ==
          correctAnswer.toString().toLowerCase();
    } else if (isTrueFalse) {
      // For true/false, correctAnswer is a bool
      return answer == correctAnswer;
    } else if (isShort) {
      // For short answer, case-insensitive comparison
      return answer.toString().trim().toLowerCase() ==
          correctAnswer.toString().trim().toLowerCase();
    }
    return false;
  }

  factory QuizQuestion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizQuestion(
      id: doc.id,
      quizId: data['quizId'] ?? '',
      type: data['type'] ?? 'mcq',
      prompt: data['prompt'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      correctAnswer: data['correctAnswer'],
      points: data['points'] ?? 1,
      explanation: data['explanation'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'quizId': quizId,
      'type': type,
      'prompt': prompt,
      'options': options,
      'correctAnswer': correctAnswer,
      'points': points,
      if (explanation != null) 'explanation': explanation,
    };
  }

  QuizQuestion copyWith({
    String? id,
    String? quizId,
    String? type,
    String? prompt,
    List<String>? options,
    dynamic correctAnswer,
    int? points,
    String? explanation,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      type: type ?? this.type,
      prompt: prompt ?? this.prompt,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      points: points ?? this.points,
      explanation: explanation ?? this.explanation,
    );
  }

  @override
  List<Object?> get props => [
        id,
        quizId,
        type,
        prompt,
        options,
        correctAnswer,
        points,
        explanation,
      ];
}
