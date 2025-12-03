import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers/course_provider.dart';
import '../../../../providers/module_provider.dart';
import '../../../../providers/progress_provider.dart';
import '../../../../shared/widgets/states.dart';
import '../../../../domain/models/models.dart';

class CoursePlayerScreen extends ConsumerStatefulWidget {
  final String courseId;
  final String? initialModuleId;

  const CoursePlayerScreen({
    super.key,
    required this.courseId,
    this.initialModuleId,
  });

  @override
  ConsumerState<CoursePlayerScreen> createState() => _CoursePlayerScreenState();
}

class _CoursePlayerScreenState extends ConsumerState<CoursePlayerScreen> {
  String? _currentModuleId;
  bool _showModuleList = false;

  @override
  void initState() {
    super.initState();
    _currentModuleId = widget.initialModuleId;
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseProvider(widget.courseId));
    final modules = ref.watch(modulesProvider(widget.courseId));

    return Scaffold(
      appBar: AppBar(
        title: course.when(
          data: (c) => Text(c?.title ?? 'Course'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Course'),
        ),
        actions: [
          IconButton(
            icon: Icon(_showModuleList ? Icons.close : Icons.list),
            onPressed: () => setState(() => _showModuleList = !_showModuleList),
          ),
        ],
      ),
      body: modules.when(
        data: (moduleList) {
          if (moduleList.isEmpty) {
            return const EmptyState(
              icon: Icons.video_library_outlined,
              title: 'No content available',
              message: 'This course has no modules yet',
            );
          }

          // Set initial module if not set
          _currentModuleId ??= moduleList.first.id;
          final currentModule = moduleList.firstWhere(
            (m) => m.id == _currentModuleId,
            orElse: () => moduleList.first,
          );

          return Stack(
            children: [
              Column(
                children: [
                  // Video Player Placeholder
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: Colors.black,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.play_circle_fill,
                              size: 72,
                              color: Colors.white70,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Video Player',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: Colors.white70),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              currentModule.videoUrl ?? 'No video URL',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Module Info
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentModule.title,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 16,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.7),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${currentModule.durationMinutes} min',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (currentModule.description != null) ...[
                            Text(
                              'Description',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(currentModule.description!),
                          ],
                          const SizedBox(height: 24),

                          // Navigation buttons
                          Row(
                            children: [
                              if (_getPreviousModule(moduleList) != null)
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      final prev =
                                          _getPreviousModule(moduleList);
                                      if (prev != null) {
                                        setState(() =>
                                            _currentModuleId = prev.id);
                                      }
                                    },
                                    icon: const Icon(Icons.arrow_back),
                                    label: const Text('Previous'),
                                  ),
                                ),
                              if (_getPreviousModule(moduleList) != null &&
                                  _getNextModule(moduleList) != null)
                                const SizedBox(width: 12),
                              if (_getNextModule(moduleList) != null)
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () {
                                      final next = _getNextModule(moduleList);
                                      if (next != null) {
                                        setState(
                                            () => _currentModuleId = next.id);
                                      }
                                    },
                                    icon: const Icon(Icons.arrow_forward),
                                    label: const Text('Next'),
                                  ),
                                ),
                            ],
                          ),

                          // Mark Complete Button
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _markModuleComplete(currentModule),
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Mark as Complete'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Module List Overlay
              if (_showModuleList)
                Positioned.fill(
                  top: MediaQuery.of(context).size.width * 9 / 16,
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Course Content',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Divider(height: 1),
                        Expanded(
                          child: ListView.separated(
                            itemCount: moduleList.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final module = moduleList[index];
                              final isCurrent = module.id == _currentModuleId;

                              return ListTile(
                                selected: isCurrent,
                                selectedTileColor:
                                    AppColors.primary.withValues(alpha: 0.1),
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isCurrent
                                        ? AppColors.primary
                                        : AppColors.primary
                                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: isCurrent
                                            ? Colors.white
                                            : AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  module.title,
                                  style: TextStyle(
                                    fontWeight: isCurrent
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                subtitle: Text('${module.durationMinutes} min'),
                                trailing: isCurrent
                                    ? const Icon(Icons.play_circle,
                                        color: AppColors.primary)
                                    : null,
                                onTap: () {
                                  setState(() {
                                    _currentModuleId = module.id;
                                    _showModuleList = false;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const LoadingState(message: 'Loading course content...'),
        error: (e, _) => ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(modulesProvider(widget.courseId)),
        ),
      ),
    );
  }

  Module? _getPreviousModule(List<Module> modules) {
    final currentIndex =
        modules.indexWhere((m) => m.id == _currentModuleId);
    if (currentIndex > 0) {
      return modules[currentIndex - 1];
    }
    return null;
  }

  Module? _getNextModule(List<Module> modules) {
    final currentIndex =
        modules.indexWhere((m) => m.id == _currentModuleId);
    if (currentIndex < modules.length - 1) {
      return modules[currentIndex + 1];
    }
    return null;
  }

  void _markModuleComplete(Module module) {
    final notifier = ref.read(progressNotifierProvider.notifier);
    notifier.updateProgress(
      courseId: widget.courseId,
      moduleId: module.id,
      percentComplete: 100,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Module marked as complete!')),
    );
  }
}
