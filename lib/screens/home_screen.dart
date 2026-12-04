import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../widgets/add_edit_task_sheet.dart';
import '../widgets/progress_summary_card.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  final TaskController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddEditSheet({TaskItem? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditTaskSheet(
        existingTask: task,
        onSave: (saved) {
          if (task == null) {
            widget.controller.addTask(saved);
          } else {
            widget.controller.updateTask(saved);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.nightMilkyMuted : AppColors.darkMilkyMuted;
    final tasks = controller.filteredTasks;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'مهامي اليومية',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'نظّم يومك بهدوء وتركيز',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (controller.completedCount > 0)
                          IconButton(
                            onPressed: () => controller.clearCompleted(),
                            tooltip: 'مسح المهام المكتملة',
                            icon: Icon(
                              Icons.cleaning_services_outlined,
                              color: muted,
                            ),
                          ),
                        IconButton.filledTonal(
                          onPressed: controller.toggleTheme,
                          tooltip: isDark ? 'المظهر الحليبي الفاتح' : 'المظهر الحليبي الغامق',
                          style: IconButton.styleFrom(
                            backgroundColor: cs.surfaceContainerHighest,
                            foregroundColor: cs.onSurface,
                          ),
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ProgressSummaryCard(
                      totalCount: controller.totalCount,
                      completedCount: controller.completedCount,
                      pendingCount: controller.pendingCount,
                      highPriorityCount: controller.highPriorityPendingCount,
                      completionRate: controller.completionRate,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: controller.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'ابحث عن مهمة...',
                        prefixIcon: Icon(Icons.search_rounded, color: muted),
                        suffixIcon: controller.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close_rounded, color: muted),
                                onPressed: () {
                                  _searchController.clear();
                                  controller.setSearchQuery('');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: TaskStatusFilter.values.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final filter = TaskStatusFilter.values[index];
                          final selected = controller.statusFilter == filter;
                          return ChoiceChip(
                            label: Text(filter.label),
                            selected: selected,
                            selectedColor: cs.primary,
                            backgroundColor: cs.surface,
                            side: BorderSide(
                              color: selected ? cs.primary : cs.outline,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? cs.onPrimary : cs.onSurface,
                            ),
                            onSelected: (_) => controller.setStatusFilter(filter),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: TaskCategory.values.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final cat = TaskCategory.values[index];
                          final selected = controller.categoryFilter == cat;
                          return FilterChip(
                            avatar: Icon(
                              cat.icon,
                              size: 15,
                              color: selected ? cs.onPrimaryContainer : muted,
                            ),
                            label: Text(cat.label),
                            selected: selected,
                            selectedColor: cs.primaryContainer,
                            backgroundColor: cs.surfaceContainerHighest,
                            side: BorderSide(
                              color: selected ? cs.primary : cs.outline,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected ? cs.onPrimaryContainer : cs.onSurface,
                            ),
                            onSelected: (_) => controller.setCategoryFilter(cat),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (tasks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.task_alt_rounded,
                            size: 44,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا توجد مهام مطابقة حالياً',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'اضغط على زر "مهمة جديدة" لإضافة مهمة والبدء بالإنجاز.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                sliver: SliverList.separated(
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onToggleComplete: () =>
                          controller.toggleTaskCompletion(task.id),
                      onTogglePin: () => controller.togglePin(task.id),
                      onEdit: () => _openAddEditSheet(task: task),
                      onDelete: () => controller.deleteTask(task.id),
                      onToggleSubTask: (subId) =>
                          controller.toggleSubTask(task.id, subId),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddEditSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'مهمة جديدة',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
