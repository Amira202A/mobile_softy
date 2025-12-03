import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/repositories.dart';
import '../domain/models/models.dart';
import 'auth_provider.dart';

/// Quiz repository provider
final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  return QuizRepository();
});

/// Quizzes for a course provider
final courseQuizzesProvider = FutureProvider.family<List<Quiz>, String>((ref, courseId) async {
  final repo = ref.read(quizRepositoryProvider);
  return repo.getQuizzesForCourse(courseId);
});

/// Quizzes for a module provider
final moduleQuizzesProvider = FutureProvider.family<List<Quiz>, String>((ref, moduleId) async {
  final repo = ref.read(quizRepositoryProvider);
  return repo.getQuizzesForModule(moduleId);
});

/// Stream quizzes for a module
final moduleQuizzesStreamProvider = StreamProvider.family<List<Quiz>, String>((ref, moduleId) {
  final repo = ref.read(quizRepositoryProvider);
  return repo.streamQuizzesForModule(moduleId);
});

/// Single quiz provider
final quizProvider = FutureProvider.family<Quiz?, String>((ref, quizId) async {
  final repo = ref.read(quizRepositoryProvider);
  return repo.getQuizById(quizId);
});

/// Quiz questions provider
final quizQuestionsProvider = FutureProvider.family<List<QuizQuestion>, String>((ref, quizId) async {
  final repo = ref.read(quizRepositoryProvider);
  return repo.getQuestionsForQuiz(quizId);
});

/// Latest quiz attempt provider
final latestQuizAttemptProvider = FutureProvider.family<QuizAttempt?, String>((ref, quizId) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      final repo = ref.read(quizRepositoryProvider);
      return repo.getLatestAttempt(user.uid, quizId);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// All attempts for a quiz provider
final quizAttemptsProvider = FutureProvider.family<List<QuizAttempt>, String>((ref, quizId) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return [];
      final repo = ref.read(quizRepositoryProvider);
      return repo.getAttemptsForQuiz(user.uid, quizId);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Quiz state for taking a quiz
class QuizState {
  final Quiz quiz;
  final List<QuizQuestion> questions;
  final Map<String, dynamic> answers;
  final int currentQuestionIndex;
  final DateTime? startedAt;
  final bool isSubmitting;
  final QuizAttempt? result;

  const QuizState({
    required this.quiz,
    required this.questions,
    this.answers = const {},
    this.currentQuestionIndex = 0,
    this.startedAt,
    this.isSubmitting = false,
    this.result,
  });

  QuizState copyWith({
    Quiz? quiz,
    List<QuizQuestion>? questions,
    Map<String, dynamic>? answers,
    int? currentQuestionIndex,
    DateTime? startedAt,
    bool? isSubmitting,
    QuizAttempt? result,
  }) {
    return QuizState(
      quiz: quiz ?? this.quiz,
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      startedAt: startedAt ?? this.startedAt,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      result: result ?? this.result,
    );
  }

  bool get isComplete => answers.length == questions.length;
  int get answeredCount => answers.length;
  QuizQuestion get currentQuestion => questions[currentQuestionIndex];
  bool get isFirstQuestion => currentQuestionIndex == 0;
  bool get isLastQuestion => currentQuestionIndex == questions.length - 1;
  bool get hasPassed => result != null && result!.percentageScore >= quiz.passingScore;
}

/// Quiz notifier for managing quiz state
class QuizNotifier extends StateNotifier<QuizState?> {
  final QuizRepository _repo;
  final String _userId;

  QuizNotifier(this._repo, this._userId) : super(null);

  void startQuiz(Quiz quiz, List<QuizQuestion> questions) {
    state = QuizState(
      quiz: quiz,
      questions: questions,
      startedAt: DateTime.now(),
    );
  }

  void answerQuestion(String questionId, dynamic answer) {
    if (state == null) return;
    state = state!.copyWith(
      answers: {...state!.answers, questionId: answer},
    );
  }

  void nextQuestion() {
    if (state == null) return;
    if (state!.currentQuestionIndex < state!.questions.length - 1) {
      state = state!.copyWith(
        currentQuestionIndex: state!.currentQuestionIndex + 1,
      );
    }
  }

  void previousQuestion() {
    if (state == null) return;
    if (state!.currentQuestionIndex > 0) {
      state = state!.copyWith(
        currentQuestionIndex: state!.currentQuestionIndex - 1,
      );
    }
  }

  void goToQuestion(int index) {
    if (state == null) return;
    if (index >= 0 && index < state!.questions.length) {
      state = state!.copyWith(currentQuestionIndex: index);
    }
  }

  Future<QuizAttempt?> submitQuiz() async {
    if (state == null || _userId.isEmpty) return null;

    state = state!.copyWith(isSubmitting: true);

    try {
      final answers = state!.questions.map((q) {
        return QuizAnswer(
          questionId: q.id,
          userAnswer: state!.answers[q.id],
          isCorrect: false, // Will be calculated by repo
        );
      }).toList();

      final attempt = await _repo.submitAttempt(
        quizId: state!.quiz.id,
        userId: _userId,
        answers: answers,
        questions: state!.questions,
        passingScore: state!.quiz.passingScore,
      );

      state = state!.copyWith(
        isSubmitting: false,
        result: attempt,
      );

      return attempt;
    } catch (e) {
      state = state!.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  void reset() {
    state = null;
  }
}

/// Quiz notifier provider
final quizNotifierProvider = StateNotifierProvider<QuizNotifier, QuizState?>((ref) {
  final authState = ref.watch(authStateProvider);
  final repo = ref.read(quizRepositoryProvider);
  
  final userId = authState.when(
    data: (user) => user?.uid ?? '',
    loading: () => '',
    error: (_, __) => '',
  );
  
  return QuizNotifier(repo, userId);
});
