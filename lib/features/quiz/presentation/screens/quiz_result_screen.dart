import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/models/models.dart';
import '../../../../providers/quiz_provider.dart';
import '../../../../shared/widgets/states.dart';

class QuizResultScreen extends ConsumerWidget {
  final String quizId;

  const QuizResultScreen({super.key, required this.quizId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizNotifierProvider);
    final quiz = ref.watch(quizProvider(quizId));

    // If we have a result from the quiz state, show it
    if (quizState?.result != null) {
      return _ResultContent(
        quizId: quizId,
        state: quizState!,
      );
    }

    // Otherwise, fetch the latest attempt
    final latestAttempt = ref.watch(latestQuizAttemptProvider(quizId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: latestAttempt.when(
        data: (attempt) {
          if (attempt == null) {
            return const ErrorState(
              title: 'No Results',
              message: 'No quiz attempt found',
            );
          }

          return quiz.when(
            data: (quizData) => _ResultFromAttempt(
              attempt: attempt,
              quiz: quizData,
            ),
            loading: () => const LoadingState(message: 'Loading quiz...'),
            error: (e, _) => ErrorState(message: e.toString()),
          );
        },
        loading: () => const LoadingState(message: 'Loading results...'),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(latestQuizAttemptProvider(quizId)),
        ),
      ),
    );
  }
}

class _ResultContent extends ConsumerWidget {
  final String quizId;
  final QuizState state;

  const _ResultContent({
    required this.quizId,
    required this.state,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = state.result!;
    final isPassed = result.percentageScore >= state.quiz.passingScore;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            ref.read(quizNotifierProvider.notifier).reset();
            context.pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _ScoreHeader(
              result: result,
              isPassed: isPassed,
              passingScore: state.quiz.passingScore,
            ),
            const SizedBox(height: 24),
            _Stats(result: result),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Review Answers',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(state.questions.length, (index) {
                    final question = state.questions[index];
                    final answer = result.answers.firstWhere(
                      (a) => a.questionId == question.id,
                      orElse: () => QuizAnswer(
                        questionId: question.id,
                        userAnswer: null,
                        isCorrect: false,
                      ),
                    );
                    return _QuestionReview(
                      questionNumber: index + 1,
                      question: question,
                      userAnswer: answer.userAnswer,
                      isCorrect: answer.isCorrect,
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _Actions(quizId: quizId),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _ResultFromAttempt extends StatelessWidget {
  final QuizAttempt attempt;
  final Quiz? quiz;

  const _ResultFromAttempt({
    required this.attempt,
    required this.quiz,
  });

  @override
  Widget build(BuildContext context) {
    final passingScore = quiz?.passingScore ?? 70;
    final isPassed = attempt.percentageScore >= passingScore;

    return SingleChildScrollView(
      child: Column(
        children: [
          _ScoreHeader(
            result: attempt,
            isPassed: isPassed,
            passingScore: passingScore,
          ),
          const SizedBox(height: 24),
          _Stats(result: attempt),
          const SizedBox(height: 24),
          if (attempt.answers.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Answer Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _AnswerSummaryList(answers: attempt.answers),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Done'),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ScoreHeader extends StatelessWidget {
  final QuizAttempt result;
  final bool isPassed;
  final int passingScore;

  const _ScoreHeader({
    required this.result,
    required this.isPassed,
    required this.passingScore,
  });

  @override
  Widget build(BuildContext context) {
    final color = isPassed ? AppColors.success : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.1),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
              border: Border.all(color: color, width: 4),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${result.percentageScore.toInt()}%',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Score',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Icon(
            isPassed ? Icons.check_circle : Icons.cancel,
            color: color,
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            isPassed ? 'Congratulations!' : 'Keep Practicing!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            isPassed
                ? 'You passed the quiz!'
                : 'You need $passingScore% to pass',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  final QuizAttempt result;

  const _Stats({required this.result});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.check_circle_outline,
              label: 'Correct',
              value: '${result.correctCount}',
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.cancel_outlined,
              label: 'Wrong',
              value: '${result.totalQuestions - result.correctCount}',
              color: AppColors.error,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.quiz_outlined,
              label: 'Total',
              value: '${result.totalQuestions}',
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  final String quizId;

  const _Actions({required this.quizId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                ref.read(quizNotifierProvider.notifier).reset();
                context.pop();
              },
              child: const Text('Done'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: () {
                ref.read(quizNotifierProvider.notifier).reset();
                ref.invalidate(quizProvider(quizId));
                ref.invalidate(quizQuestionsProvider(quizId));
                context.pop();
                context.push('/quiz/$quizId');
              },
              child: const Text('Try Again'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionReview extends StatelessWidget {
  final int questionNumber;
  final QuizQuestion question;
  final dynamic userAnswer;
  final bool isCorrect;

  const _QuestionReview({
    required this.questionNumber,
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCorrect ? Icons.check : Icons.close,
                        size: 16,
                        color: isCorrect ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Q$questionNumber',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isCorrect ? AppColors.success : AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
                if (question.points > 1) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${question.points} pts',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 12),
            ...List.generate(question.options.length, (index) {
              final isUserAnswer = userAnswer == index;
              final isCorrectAnswer = _isCorrectOption(index);
              Color? bgColor;
              Color? borderColor;

              if (isCorrectAnswer) {
                bgColor = AppColors.success.withValues(alpha: 0.1);
                borderColor = AppColors.success;
              } else if (isUserAnswer && !isCorrect) {
                bgColor = AppColors.error.withValues(alpha: 0.1);
                borderColor = AppColors.error;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: borderColor ?? Colors.grey.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCorrectAnswer
                            ? AppColors.success
                            : isUserAnswer
                                ? AppColors.error
                                : Colors.grey[300],
                      ),
                      child: Center(
                        child: Text(
                          String.fromCharCode(65 + index),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: (isCorrectAnswer || isUserAnswer)
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        question.options[index],
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (isCorrectAnswer)
                      const Icon(
                        Icons.check,
                        color: AppColors.success,
                        size: 20,
                      ),
                    if (isUserAnswer && !isCorrect)
                      const Icon(
                        Icons.close,
                        color: AppColors.error,
                        size: 20,
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  bool _isCorrectOption(int index) {
    // Handle correctAnswer being an int index or the actual answer value
    if (question.correctAnswer is int) {
      return question.correctAnswer == index;
    }
    if (question.correctAnswer is String) {
      return question.options[index] == question.correctAnswer;
    }
    return false;
  }
}

class _AnswerSummaryList extends StatelessWidget {
  final List<QuizAnswer> answers;

  const _AnswerSummaryList({required this.answers});

  @override
  Widget build(BuildContext context) {
    final correct = answers.where((a) => a.isCorrect).length;
    final wrong = answers.where((a) => !a.isCorrect).length;

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.check_circle, color: AppColors.success),
          title: const Text('Correct Answers'),
          trailing: Text(
            '$correct',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.cancel, color: AppColors.error),
          title: const Text('Wrong Answers'),
          trailing: Text(
            '$wrong',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
        ),
      ],
    );
  }
}
