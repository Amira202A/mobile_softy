import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers/course_provider.dart';
import '../../../../providers/module_provider.dart';
import '../../../../providers/progress_provider.dart';
import '../../../../providers/review_provider.dart';
import '../../../../shared/widgets/states.dart';
import '../../../../shared/widgets/skeleton_loading.dart';
import '../../../../domain/models/models.dart';

class CourseDetailScreen extends ConsumerWidget {
  final String courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseStreamProvider(courseId));
    final modules = ref.watch(modulesProvider(courseId));
    final isEnrolled = ref.watch(isEnrolledProvider(courseId));
    final progress = ref.watch(courseProgressStreamProvider(courseId));
    final reviews = ref.watch(courseReviewsProvider(courseId));

    return course.when(
      data: (courseData) {
        if (courseData == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const ErrorState(
              title: 'Course not found',
              message: 'This course may have been removed',
            ),
          );
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, courseData),
              SliverToBoxAdapter(
                child: _buildCourseInfo(context, courseData),
              ),
              SliverToBoxAdapter(
                child: _buildModulesSection(context, ref, modules, isEnrolled),
              ),
              SliverToBoxAdapter(
                child: _buildReviewsSection(context, reviews),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
          bottomNavigationBar: _buildBottomBar(
            context,
            ref,
            courseData,
            isEnrolled,
            progress,
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const LoadingState(message: 'Loading course...'),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(courseStreamProvider(courseId)),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Course course) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (course.thumbnailUrl != null)
              Image.network(
                course.thumbnailUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.play_circle_outline,
                    size: 64,
                    color: AppColors.primary,
                  ),
                ),
              )
            else
              Container(
                color: AppColors.primary.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.play_circle_outline,
                  size: 64,
                  color: AppColors.primary,
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            if (course.previewVideoUrl != null)
              Positioned(
                right: 16,
                bottom: 16,
                child: FilledButton.icon(
                  onPressed: () {
                    // TODO: Play preview video
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Preview'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseInfo(BuildContext context, Course course) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  course.teacherName.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                course.teacherName,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(
                context,
                Icons.signal_cellular_alt,
                course.level,
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                context,
                Icons.category,
                course.category,
              ),
              const SizedBox(width: 8),
              if (course.ratingCount > 0)
                _buildInfoChip(
                  context,
                  Icons.star,
                  '${course.ratingAvg.toStringAsFixed(1)} (${course.ratingCount})',
                  iconColor: Colors.amber,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'About this course',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            course.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (course.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: course.tags.map((tag) {
                return Chip(
                  label: Text(tag),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(
    BuildContext context,
    IconData icon,
    String label, {
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildModulesSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Module>> modules,
    AsyncValue<bool> isEnrolled,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Course Content',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          modules.when(
            data: (moduleList) {
              if (moduleList.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No modules available yet'),
                  ),
                );
              }

              final enrolled = isEnrolled.valueOrNull ?? false;

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: moduleList.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final module = moduleList[index];
                  final isLocked = !enrolled && index > 0;

                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isLocked
                            ? Colors.grey.withValues(alpha: 0.2)
                            : AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: isLocked
                            ? const Icon(Icons.lock, color: Colors.grey)
                            : Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    title: Text(
                      module.title,
                      style: TextStyle(
                        color: isLocked ? Colors.grey : null,
                      ),
                    ),
                    subtitle: Text(
                      _formatDuration(module.durationMinutes),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: isLocked
                        ? null
                        : const Icon(
                            Icons.play_circle_outline,
                            color: AppColors.primary,
                          ),
                    onTap: isLocked
                        ? null
                        : () {
                            context.push(
                              AppRoutes.coursePlayer(
                                courseId,
                                moduleId: module.id,
                              ),
                            );
                          },
                  );
                },
              );
            },
            loading: () => const SkeletonModuleList(),
            error: (e, _) => Center(
              child: Text('Error loading modules: $e'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(
    BuildContext context,
    AsyncValue<List<Review>> reviews,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reviews',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          reviews.when(
            data: (reviewList) {
              if (reviewList.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No reviews yet'),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviewList.take(3).length,
                itemBuilder: (context, index) {
                  final review = reviewList[index];
                  return _ReviewCard(review: review);
                },
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (e, _) => Center(
              child: Text('Error loading reviews: $e'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    WidgetRef ref,
    Course course,
    AsyncValue<bool> isEnrolled,
    AsyncValue<Progress?> progress,
  ) {
    return Container(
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
        child: isEnrolled.when(
          data: (enrolled) {
            if (enrolled) {
              return progress.when(
                data: (prog) {
                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Progress',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(prog?.percentComplete ?? 0).toStringAsFixed(0)}% complete',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          context.push(AppRoutes.coursePlayer(courseId));
                        },
                        icon: Icon(
                          prog?.isCompleted == true
                              ? Icons.replay
                              : Icons.play_arrow,
                        ),
                        label: Text(
                          prog?.isCompleted == true ? 'Review' : 'Continue',
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (_, __) => FilledButton.icon(
                  onPressed: () {
                    context.push(AppRoutes.coursePlayer(courseId));
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Learning'),
                ),
              );
            }

            return Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.priceDisplay,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                      ),
                      if (course.enrollmentCount > 0)
                        Text(
                          '${course.enrollmentCount} students',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      // TODO: Handle enrollment/payment
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enrollment flow coming soon!'),
                        ),
                      );
                    },
                    child: Text(course.isFree ? 'Enroll for Free' : 'Enroll Now'),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (_, __) => FilledButton(
            onPressed: () {
              // TODO: Handle enrollment/payment
            },
            child: const Text('Enroll Now'),
          ),
        ),
      ),
    );
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours}h ${mins}m';
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Text(
                    'U',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Student',
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < review.rating
                                ? Icons.star
                                : Icons.star_border,
                            size: 14,
                            color: Colors.amber,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (review.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                review.comment,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
