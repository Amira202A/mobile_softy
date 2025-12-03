import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/course_provider.dart';
import '../../../../providers/progress_provider.dart';
import '../../../../providers/promotion_provider.dart';
import '../../../../shared/widgets/course_card.dart';
import '../../../../shared/widgets/states.dart';
import '../../../../shared/widgets/skeleton_loading.dart';
import '../../../../domain/models/models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileStreamProvider);
    final courses = ref.watch(publishedCoursesProvider);
    final progressStream = ref.watch(userProgressStreamProvider);
    final promotions = ref.watch(activePromotionsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(publishedCoursesProvider);
          ref.invalidate(userProgressStreamProvider);
          ref.invalidate(activePromotionsProvider);
        },
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                  userProfile.when(
                    data: (profile) => Text(
                      profile?.name ?? 'Student',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    loading: () => Container(
                      height: 20,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    error: (_, __) => const Text('Student'),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Notifications coming soon!')),
                    );
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),

            // Active Promotions Banner
            _buildPromotionsBanner(context, promotions),

            // Continue Learning Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Continue Learning',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ),

            _buildContinueLearning(context, ref, progressStream, courses),

            // Popular Courses Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Popular Courses',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.explore),
                      child: const Text('See All'),
                    ),
                  ],
                ),
              ),
            ),

            _buildPopularCourses(context, ref, courses),

            // Bottom padding
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildPromotionsBanner(
    BuildContext context,
    AsyncValue promotions,
  ) {
    return promotions.when(
      data: (promos) {
        final promoList = promos as List;
        if (promoList.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        final promo = promoList.first;
        return SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          promo.type == 'percent'
                              ? '${promo.value.toStringAsFixed(0)}% OFF'
                              : 'SPECIAL OFFER',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        promo.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      if (promo.code != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Use code: ${promo.code}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.local_offer,
                  color: Colors.white,
                  size: 48,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: SkeletonCard(height: 120),
        ),
      ),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
    );
  }

  Widget _buildContinueLearning(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Progress>> progressStream,
    AsyncValue<List<Course>> courses,
  ) {
    return progressStream.when(
      data: (progressList) {
        final inProgress =
            progressList.where((p) => !p.isCompleted).toList();
        if (inProgress.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: EmptyState(
                icon: Icons.play_circle_outline,
                title: 'No courses in progress',
                message: 'Start learning by exploring our courses',
              ),
            ),
          );
        }

        return SliverToBoxAdapter(
          child: SizedBox(
            height: 200,
            child: courses.when(
              data: (allCourses) {
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: inProgress.length,
                  itemBuilder: (context, index) {
                    final progress = inProgress[index];
                    final matchingCourses = allCourses
                        .where((c) => c.id == progress.courseId)
                        .toList();
                    if (matchingCourses.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final course = matchingCourses.first;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: SizedBox(
                        width: 280,
                        child: _ContinueLearningCard(
                          courseTitle: course.title,
                          thumbnailUrl: course.thumbnailUrl ?? '',
                          progress: progress.percentComplete,
                          onTap: () => context.push(
                            AppRoutes.courseDetail(course.id),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => _buildHorizontalSkeleton(),
              error: (e, _) => Center(
                child: ErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(publishedCoursesProvider),
                ),
              ),
            ),
          ),
        );
      },
      loading: () => SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: _buildHorizontalSkeleton(),
        ),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(userProgressStreamProvider),
        ),
      ),
    );
  }

  Widget _buildHorizontalSkeleton() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: 2,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: SizedBox(
          width: 280,
          child: SkeletonCard(height: 180),
        ),
      ),
    );
  }

  Widget _buildPopularCourses(
    BuildContext context,
    WidgetRef ref,
    AsyncValue courses,
  ) {
    return courses.when(
      data: (courseData) {
        final courseList = courseData as List<Course>;
        // Sort by enrollment count (most popular)
        final sortedCourses = List<Course>.from(courseList)
          ..sort((a, b) => b.enrollmentCount.compareTo(a.enrollmentCount));
        final displayCourses = sortedCourses.take(5).toList();

        if (displayCourses.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: EmptyState(
                icon: Icons.school_outlined,
                title: 'No courses available',
                message: 'Check back later for new courses',
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final course = displayCourses[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CourseCard(
                    course: course,
                    onTap: () => context.push(
                      AppRoutes.courseDetail(course.id),
                    ),
                  ),
                );
              },
              childCount: displayCourses.length,
            ),
          ),
        );
      },
      loading: () => SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: SkeletonCourseCard(),
            ),
            childCount: 3,
          ),
        ),
      ),
      error: (e, _) => SliverToBoxAdapter(
        child: ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(publishedCoursesProvider),
        ),
      ),
    );
  }
}

class _ContinueLearningCard extends StatelessWidget {
  final String courseTitle;
  final String thumbnailUrl;
  final double progress;
  final VoidCallback onTap;

  const _ContinueLearningCard({
    required this.courseTitle,
    required this.thumbnailUrl,
    required this.progress,
    required this.onTap,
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
            // Thumbnail
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  thumbnailUrl.isNotEmpty
                      ? Image.network(
                          thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholder(),
                        )
                      : _buildPlaceholder(),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    courseTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress / 100,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.2),
                            valueColor:
                                const AlwaysStoppedAnimation(AppColors.primary),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${progress.toStringAsFixed(0)}%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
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
