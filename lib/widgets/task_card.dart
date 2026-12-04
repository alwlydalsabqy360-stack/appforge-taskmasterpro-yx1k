import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatefulWidget {
  final TaskItem task;
  final VoidCallback onToggleComplete;
  final VoidCallback onTogglePin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onToggleSubTask;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onTogglePin,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleSubTask,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final mutedColor = isDark ? AppColors.nightMilkyMuted : AppColors.darkMilkyMuted;

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.priorityHigh.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.priorityHigh,
          size: 26,
        ),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: task.isCompleted
              ? cs.surface.withValues(alpha: 0.65)
              : cs.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: task.isPinned && !task.isCompleted
                ? cs.primary.withValues(alpha: 0.45)
                : cs.outline,
            width: task.isPinned && !task.isCompleted ? 1.4 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: widget.onEdit,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: widget.onToggleComplete,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(top: 2),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: task.isCompleted
                              ? cs.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: task.isCompleted
                                ? cs.primary
                                : task.priority.color,
                            width: 2,
                          ),
                        ),
                        child: task.isCompleted
                            ? Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: cs.onPrimary,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: task.isCompleted
                                  ? mutedColor
                                  : cs.onSurface,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: mutedColor,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onTogglePin,
                      visualDensity: VisualDensity.compact,
                      tooltip: task.isPinned ? 'إلغاء التثبيت' : 'تثبيت المهمة',
                      icon: Icon(
                        task.isPinned
                            ? Icons.push_pin_rounded
                            : Icons.push_pin_outlined,
                        size: 19,
                        color: task.isPinned ? cs.primary : mutedColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _TagChip(
                      icon: task.category.icon,
                      label: task.category.label,
                      bgColor: cs.surfaceContainerHighest,
                      fgColor: cs.onSurface,
                    ),
                    _TagChip(
                      dotColor: task.priority.color,
                      label: 'أولوية ${task.priority.label}',
                      bgColor: task.priority.color.withValues(alpha: 0.12),
                      fgColor: task.priority.color,
                    ),
                    if (task.dueDate != null)
                      _TagChip(
                        icon: Icons.calendar_today_rounded,
                        label: _formatDate(task.dueDate!),
                        bgColor: task.isOverdue
                            ? AppColors.priorityHigh.withValues(alpha: 0.14)
                            : cs.surfaceContainerHighest,
                        fgColor: task.isOverdue
                            ? AppColors.priorityHigh
                            : mutedColor,
                      ),
                    if (task.subTasks.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        child: _TagChip(
                          icon: _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.checklist_rounded,
                          label:
                              '${task.completedSubTasksCount}/${task.subTasks.length}',
                          bgColor: cs.primaryContainer,
                          fgColor: cs.onPrimaryContainer,
                        ),
                      ),
                  ],
                ),
                if (_expanded && task.subTasks.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, color: cs.outline),
                  const SizedBox(height: 8),
                  ...task.subTasks.map(
                    (sub) => InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => widget.onToggleSubTask(sub.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              sub.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 18,
                              color: sub.isCompleted
                                  ? AppColors.successSage
                                  : mutedColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                sub.title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: sub.isCompleted
                                      ? mutedColor
                                      : cs.onSurface,
                                  decoration: sub.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'غداً';
    if (diff == -1) return 'أمس';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _TagChip extends StatelessWidget {
  final IconData? icon;
  final Color? dotColor;
  final String label;
  final Color bgColor;
  final Color fgColor;

  const _TagChip({
    this.icon,
    this.dotColor,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fgColor),
            const SizedBox(width: 5),
          ] else if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
