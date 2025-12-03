import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../providers/course_provider.dart';
import '../../../../shared/widgets/course_card.dart';
import '../../../../shared/widgets/states.dart';
import '../../../../shared/widgets/skeleton_loading.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final currentFilters = ref.read(courseFiltersProvider);
    ref.read(courseFiltersProvider.notifier).state =
        currentFilters.copyWith(searchQuery: query.isEmpty ? null : query);
  }

  void _clearFilters() {
    ref.read(courseFiltersProvider.notifier).state = const CourseFilters();
    _searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(publishedCoursesProvider);
    final filters = ref.watch(courseFiltersProvider);
    final categories = ref.watch(categoriesProvider);
    final levels = ref.watch(levelsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Courses'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search courses...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearch('');
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() {}),
              onSubmitted: _onSearch,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(filters.category ?? 'Category'),
                    selected: filters.category != null,
                    onSelected: (_) => _showCategoryPicker(context, categories),
                    avatar: filters.category != null
                        ? null
                        : const Icon(Icons.category, size: 18),
                    deleteIcon: filters.category != null
                        ? const Icon(Icons.close, size: 18)
                        : null,
                    onDeleted: filters.category != null
                        ? () {
                            ref.read(courseFiltersProvider.notifier).state =
                                filters.clearCategory();
                          }
                        : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(filters.level ?? 'Level'),
                    selected: filters.level != null,
                    onSelected: (_) => _showLevelPicker(context, levels),
                    avatar: filters.level != null
                        ? null
                        : const Icon(Icons.signal_cellular_alt, size: 18),
                    deleteIcon: filters.level != null
                        ? const Icon(Icons.close, size: 18)
                        : null,
                    onDeleted: filters.level != null
                        ? () {
                            ref.read(courseFiltersProvider.notifier).state =
                                filters.clearLevel();
                          }
                        : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(filters.type != null
                        ? (filters.type == 'free' ? 'Free' : 'Paid')
                        : 'Price'),
                    selected: filters.type != null,
                    onSelected: (_) => _showTypePicker(context),
                    avatar: filters.type != null
                        ? null
                        : const Icon(Icons.attach_money, size: 18),
                    deleteIcon: filters.type != null
                        ? const Icon(Icons.close, size: 18)
                        : null,
                    onDeleted: filters.type != null
                        ? () {
                            ref.read(courseFiltersProvider.notifier).state =
                                filters.clearType();
                          }
                        : null,
                  ),
                ),
                if (filters.hasFilters)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(
                      label: const Text('Clear All'),
                      avatar: const Icon(Icons.clear_all, size: 18),
                      onPressed: _clearFilters,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: courses.when(
              data: (courseList) {
                if (courseList.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off,
                    title: filters.hasFilters
                        ? 'No matching courses'
                        : 'No courses available',
                    message: filters.hasFilters
                        ? 'Try adjusting your filters'
                        : 'Check back later for new courses',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(publishedCoursesProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: courseList.length,
                    itemBuilder: (context, index) {
                      final course = courseList[index];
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
                );
              },
              loading: () => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 5,
                itemBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: SkeletonCourseCard(),
                ),
              ),
              error: (e, _) => ErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(publishedCoursesProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCategoryPicker(
    BuildContext context,
    AsyncValue<List<String>> categories,
  ) {
    categories.whenData((categoryList) {
      showModalBottomSheet(
        context: context,
        builder: (ctx) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Select Category',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: categoryList.length,
                    itemBuilder: (context, index) {
                      final category = categoryList[index];
                      return ListTile(
                        title: Text(category),
                        trailing: ref.read(courseFiltersProvider).category ==
                                category
                            ? const Icon(Icons.check, color: AppColors.primary)
                            : null,
                        onTap: () {
                          ref.read(courseFiltersProvider.notifier).state = ref
                              .read(courseFiltersProvider)
                              .copyWith(category: category);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  void _showLevelPicker(BuildContext context, List<String> levels) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Select Level',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              const Divider(height: 1),
              ...levels.map((level) {
                return ListTile(
                  title: Text(level),
                  trailing: ref.read(courseFiltersProvider).level == level
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    ref.read(courseFiltersProvider.notifier).state = ref
                        .read(courseFiltersProvider)
                        .copyWith(level: level);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showTypePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Select Price Type',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.money_off),
                title: const Text('Free'),
                trailing: ref.read(courseFiltersProvider).type == 'free'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  ref.read(courseFiltersProvider.notifier).state = ref
                      .read(courseFiltersProvider)
                      .copyWith(type: 'free');
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Paid'),
                trailing: ref.read(courseFiltersProvider).type == 'paid'
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  ref.read(courseFiltersProvider.notifier).state = ref
                      .read(courseFiltersProvider)
                      .copyWith(type: 'paid');
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
