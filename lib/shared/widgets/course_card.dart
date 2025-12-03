import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/theme.dart';
import '../../domain/models/models.dart';

/// Course card widget for displaying course in lists
class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback? onTap;
  final double? progress;
  final bool showProgress;

  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
    this.progress,
    this.showProgress = false,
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
                  if (course.thumbnailUrl != null)
                    CachedNetworkImage(
                      imageUrl: course.thumbnailUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.gray200,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.gray200,
                        child: const Icon(Icons.image_not_supported),
                      ),
                    )
                  else
                    Container(
                      color: AppColors.primaryContainer,
                      child: const Center(
                        child: Icon(Icons.school, size: 48, color: AppColors.primary),
                      ),
                    ),
                  // Price badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _PriceBadge(course: course),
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
                  // Title
                  Text(
                    course.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Teacher
                  Text(
                    course.teacherName,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Rating
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: AppColors.starFilled),
                      const SizedBox(width: 4),
                      Text(
                        course.ratingAvg.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        ' (${course.ratingCount})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      // Level chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          course.level,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  // Progress bar
                  if (showProgress && progress != null) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress! / 100,
                      backgroundColor: AppColors.gray200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${progress!.toInt()}% complete',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact course card for horizontal lists
class CourseCardCompact extends StatelessWidget {
  final Course course;
  final VoidCallback? onTap;
  final double width;

  const CourseCardCompact({
    super.key,
    required this.course,
    this.onTap,
    this.width = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (course.thumbnailUrl != null)
                      CachedNetworkImage(
                        imageUrl: course.thumbnailUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.gray200,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.gray200,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      )
                    else
                      Container(color: AppColors.primaryContainer),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: _PriceBadge(course: course, compact: true),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 12, color: AppColors.starFilled),
                        const SizedBox(width: 2),
                        Text(
                          course.ratingAvg.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  final Course course;
  final bool compact;

  const _PriceBadge({required this.course, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: course.isFree ? AppColors.freeBadge : AppColors.paidBadge,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        course.priceDisplay,
        style: TextStyle(
          color: Colors.white,
          fontSize: compact ? 10 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
