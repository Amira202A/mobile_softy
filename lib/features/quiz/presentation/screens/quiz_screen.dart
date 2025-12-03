import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers/quiz_provider.dart';
import '../../../../shared/widgets/states.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  bool _quizStarted = false;

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(quizProvider(widget.quizId));
    final questions = ref.watch(quizQuestionsProvider(widget.quizId));
    final quizState = ref.watch(quizNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: quiz.when(
          data: (q) => Text(q?.title ?? 'Quiz'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Quiz'),
        ),
      ),
      body: quiz.when(
        data: (quizData) {
          if (quizData == null) {
            return const ErrorState(
              title: 'Quiz not found',
              message: 'This quiz may have been removed',
            );
          }

          if (!_quizStarted) {
            return _buildStartScreen(context, quizData, questions);
          }

          if (quizState == null) {
            return const LoadingState(message: 'Starting quiz...');
          }

          return _buildQuizContent(context, quizState);
        },
        loading: () => const LoadingState(message: 'Loading quiz...'),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(quizProvider(widget.quizId)),
        ),
      ),
    );
  }

  Widget _buildStartScreen(
    BuildContext context,
    quiz,
    AsyncValue questions,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            quiz.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          if (quiz.description != null) ...[
            Text(
              quiz.description!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
          ],
          _InfoRow(
            icon: Icons.timer_outlined,
            label: 'Time Limit',
            value: quiz.timeLimitMinutes != null
                ? '${quiz.timeLimitMinutes} minutes'
                : 'No limit',
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.check_circle_outline,
            label: 'Passing Score',
            value: '${quiz.passingScore}%',
          ),
          const SizedBox(height: 12),
          questions.when(
            data: (qs) => _InfoRow(
              icon: Icons.quiz_outlined,
              label: 'Questions',
              value: '${qs.length}',
            ),
            loading: () => const _InfoRow(
              icon: Icons.quiz_outlined,
              label: 'Questions',
              value: 'Loading...',
            ),
            error: (_, __) => const _InfoRow(
              icon: Icons.quiz_outlined,
              label: 'Questions',
              value: 'Error',
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: questions.when(
              data: (qs) => FilledButton.icon(
                onPressed: qs.isNotEmpty
                    ? () {
                        ref.read(quizNotifierProvider.notifier).startQuiz(
                              quiz,
                              qs,
                            );
                        setState(() => _quizStarted = true);
                      }
                    : null,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Quiz'),
              ),
              loading: () => const FilledButton(
                onPressed: null,
                child: Text('Loading...'),
              ),
              error: (_, __) => const FilledButton(
                onPressed: null,
                child: Text('Error loading questions'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizContent(BuildContext context, QuizState state) {
    final question = state.currentQuestion;

    return Column(
      children: [
        LinearProgressIndicator(
          value: (state.currentQuestionIndex + 1) / state.questions.length,
          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Question ${state.currentQuestionIndex + 1}/${state.questions.length}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const Spacer(),
                    if (question.points > 1)
                      Chip(
                        label: Text('${question.points} pts'),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                ...List.generate(question.options.length, (index) {
                  final isSelected = state.answers[question.id] == index;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OptionCard(
                      option: question.options[index],
                      index: index,
                      isSelected: isSelected,
                      onTap: () {
                        ref
                            .read(quizNotifierProvider.notifier)
                            .answerQuestion(question.id, index);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                if (!state.isFirstQuestion)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(quizNotifierProvider.notifier).previousQuestion();
                      },
                      child: const Text('Previous'),
                    ),
                  ),
                if (!state.isFirstQuestion) const SizedBox(width: 12),
                Expanded(
                  child: state.isLastQuestion
                      ? FilledButton(
                          onPressed: state.isComplete && !state.isSubmitting
                              ? () => _submitQuiz()
                              : null,
                          child: state.isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Submit'),
                        )
                      : FilledButton(
                          onPressed: state.answers.containsKey(question.id)
                              ? () {
                                  ref.read(quizNotifierProvider.notifier).nextQuestion();
                                }
                              : null,
                          child: const Text('Next'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitQuiz() async {
    final attempt = await ref.read(quizNotifierProvider.notifier).submitQuiz();
    if (attempt != null && mounted) {
      context.pushReplacement(AppRoutes.quizResult(widget.quizId));
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(label),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String option;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.option,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSelected ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.grey.withValues(alpha: 0.3),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  option,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
