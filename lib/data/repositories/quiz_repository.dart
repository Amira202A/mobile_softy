import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/models.dart';

/// Repository for Quiz operations
class QuizRepository {
  final FirebaseFirestore _firestore;

  QuizRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _quizzesRef =>
      _firestore.collection('quizzes');

  CollectionReference<Map<String, dynamic>> get _questionsRef =>
      _firestore.collection('quizQuestions');

  CollectionReference<Map<String, dynamic>> get _attemptsRef =>
      _firestore.collection('quizAttempts');

  /// Get quizzes for a course
  Future<List<Quiz>> getQuizzesForCourse(String courseId) async {
    final snapshot =
        await _quizzesRef.where('courseId', isEqualTo: courseId).get();
    return snapshot.docs.map((doc) => Quiz.fromFirestore(doc)).toList();
  }

  /// Get quizzes for a module
  Future<List<Quiz>> getQuizzesForModule(String moduleId) async {
    final snapshot =
        await _quizzesRef.where('moduleId', isEqualTo: moduleId).get();
    return snapshot.docs.map((doc) => Quiz.fromFirestore(doc)).toList();
  }

  /// Get a single quiz by ID
  Future<Quiz?> getQuizById(String quizId) async {
    final doc = await _quizzesRef.doc(quizId).get();
    if (!doc.exists) return null;
    return Quiz.fromFirestore(doc);
  }

  /// Get questions for a quiz
  Future<List<QuizQuestion>> getQuestionsForQuiz(String quizId) async {
    final snapshot =
        await _questionsRef.where('quizId', isEqualTo: quizId).get();
    return snapshot.docs.map((doc) => QuizQuestion.fromFirestore(doc)).toList();
  }

  /// Get latest attempt for a user on a quiz
  Future<QuizAttempt?> getLatestAttempt(String userId, String quizId) async {
    final snapshot = await _attemptsRef
        .where('userId', isEqualTo: userId)
        .where('quizId', isEqualTo: quizId)
        .orderBy('submittedAt', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return QuizAttempt.fromFirestore(snapshot.docs.first);
  }

  /// Get all attempts for a user on a quiz
  Future<List<QuizAttempt>> getAttemptsForQuiz(
      String userId, String quizId) async {
    final snapshot = await _attemptsRef
        .where('userId', isEqualTo: userId)
        .where('quizId', isEqualTo: quizId)
        .orderBy('submittedAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => QuizAttempt.fromFirestore(doc)).toList();
  }

  /// Submit a quiz attempt
  Future<QuizAttempt> submitAttempt({
    required String quizId,
    required String userId,
    required List<QuizAnswer> answers,
    required List<QuizQuestion> questions,
    required int passingScore,
  }) async {
    // Calculate score
    int correctCount = 0;
    final List<QuizAnswer> gradedAnswers = [];

    for (final answer in answers) {
      final question = questions.firstWhere(
        (q) => q.id == answer.questionId,
        orElse: () =>
            throw Exception('Question not found: ${answer.questionId}'),
      );
      final isCorrect = question.isAnswerCorrect(answer.userAnswer);
      if (isCorrect) correctCount++;
      gradedAnswers.add(QuizAnswer(
        questionId: answer.questionId,
        userAnswer: answer.userAnswer,
        isCorrect: isCorrect,
      ));
    }

    final totalQuestions = questions.length;
    final percentageScore =
        totalQuestions > 0 ? (correctCount / totalQuestions) * 100 : 0.0;

    final attempt = QuizAttempt(
      id: '',
      quizId: quizId,
      userId: userId,
      correctCount: correctCount,
      totalQuestions: totalQuestions,
      percentageScore: percentageScore,
      startedAt:
          DateTime.now().subtract(const Duration(minutes: 5)), // Approximate
      submittedAt: DateTime.now(),
      answers: gradedAnswers,
    );

    final docRef = await _attemptsRef.add(attempt.toFirestore());
    return attempt.copyWith(id: docRef.id);
  }

  /// Stream quizzes for a module
  Stream<List<Quiz>> streamQuizzesForModule(String moduleId) {
    return _quizzesRef.where('moduleId', isEqualTo: moduleId).snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => Quiz.fromFirestore(doc)).toList());
  }
}
