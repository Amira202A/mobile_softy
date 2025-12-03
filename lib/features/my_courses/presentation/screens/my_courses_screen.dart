import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers/course_provider.dart';
import '../../../../providers/progress_provider.dart';
import '../../../../shared/widgets/course_card.dart';
import '../../../../shared/widgets/states.dart';
import '../../../../shared/widgets/skeleton_loading.dart';
import '../../../../domain/models/models.dart';

class MyCoursesScreen extends ConsumerWidget {
  const MyCoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enrolledCourses = ref.watch(enrolledCoursesProvider);
    final progressStream = ref.watch(userProgressStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Courses'),
      ),
      body: enrolledCourses.when(
        data: (courses) {
          if (courses.isEmpty) {
            return const EmptyState(
              icon: Icons.school_outlined,
              title: 'No enrolled courses',
              message: 'Start learning by enrolling in a course',
              actionLabel: 'Explore Courses',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(enrolledCoursesProvider);
              ref.invalidate(userProgressStreamProvider);
            },
            child: progressStream.when(
              data: (progressList) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    final progress = progressList.firstWhere(
                      (p) => p.courseId == course.id,
                      orElse: () => Progress(
                        id: '',
                        userId: '',
                        courseId: course.id,
                        updatedAt: DateTime.now(),
                      ),
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _EnrolledCourseCard(
                        course: course,
                        progress: progress,
                        onTap: () =>
                            context.push(AppRoutes.courseDetail(course.id)),
                        onContinue: () => context
                            .push(AppRoutes.coursePlayer(course.id)),
                      ),
                    );
                  },
                );
              },
              loading: () => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final course = courses[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CourseCard(
                      course: course,
                      onTap: () =>
                          context.push(AppRoutes.courseDetail(course.id)),
                    ),
                  );
                },
              ),
              error: (e, _) => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final course = courses[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CourseCard(
                      course: course,
                      onTap: () =>
                          context.push(AppRoutes.courseDetail(course.id)),
                    ),
                  );
                },
              ),
            ),
          );
        },
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 3,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SkeletonCourseCard(),
          ),
        ),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(enrolledCoursesProvider),
        ),
      ),
    );
  }
}

class _EnrolledCourseCard extends StatelessWidget {
  final Course course;
  final Progress progress;
  final VoidCallback onTap;
  final VoidCallback onContinue;

  const _EnrolledCourseCard({
    required this.course,
    required this.progress,
    required this.onTap,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (course.thumbnailUrl != null)
                    Image.network(
                      course.thumbnailUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholder(),
                    )
                  else
                    _buildPlaceholder(),
                  if (progress.isCompleted)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Completed',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    course.teacherName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress.percentComplete / 100,
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.2),
                                valueColor: const AlwaysStoppedAnimation(
                                    AppColors.primary),
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${progress.percentComplete.toStringAsFixed(0)}% complete',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: onContinue,
                        icon: Icon(
                          progress.isCompleted
                              ? Icons.replay
                              : Icons.play_arrow,
                          size: 18,
                        ),
                        label: Text(
                          progress.isCompleted ? 'Review' : 'Continue',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.1),
      child: const Icon(
        Icons.play_circle_outline,
        size: 48,
        color: AppColors.primary,
      ),
    );
  }
}
