import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

/// Star rating display widget
class StarRating extends StatelessWidget {
  final double rating;
  final int maxRating;
  final double size;
  final Color? filledColor;
  final Color? emptyColor;
  final bool showValue;

  const StarRating({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = 16,
    this.filledColor,
    this.emptyColor,
    this.showValue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(maxRating, (index) {
          final starValue = index + 1;
          IconData iconData;
          Color color;

          if (rating >= starValue) {
            iconData = Icons.star;
            color = filledColor ?? AppColors.starFilled;
          } else if (rating >= starValue - 0.5) {
            iconData = Icons.star_half;
            color = filledColor ?? AppColors.starFilled;
          } else {
            iconData = Icons.star_border;
            color = emptyColor ?? AppColors.starEmpty;
          }

          return Icon(iconData, size: size, color: color);
        }),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size * 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

/// Interactive star rating for input
class StarRatingInput extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onChanged;
  final int maxRating;
  final double size;

  const StarRatingInput({
    super.key,
    required this.rating,
    required this.onChanged,
    this.maxRating = 5,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starValue = index + 1;
        return GestureDetector(
          onTap: () => onChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              rating >= starValue ? Icons.star : Icons.star_border,
              size: size,
              color: rating >= starValue
                  ? AppColors.starFilled
                  : AppColors.starEmpty,
            ),
          ),
        );
      }),
    );
  }
}

/// Progress indicator with label
class ProgressIndicatorWithLabel extends StatelessWidget {
  final double value;
  final String? label;
  final Color? color;
  final double height;

  const ProgressIndicatorWithLabel({
    super.key,
    required this.value,
    this.label,
    this.color,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: value,
            minHeight: height,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(
              color ?? Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Circular progress with percentage
class CircularProgressWithPercent extends StatelessWidget {
  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final TextStyle? textStyle;

  const CircularProgressWithPercent({
    super.key,
    required this.value,
    this.size = 60,
    this.strokeWidth = 6,
    this.color,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: value,
            strokeWidth: strokeWidth,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(
              color ?? Theme.of(context).colorScheme.primary,
            ),
          ),
          Center(
            child: Text(
              '${(value * 100).toInt()}%',
              style: textStyle ??
                  Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
