import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';

class AddEditTaskSheet extends StatefulWidget {
  final TaskItem? existingTask;
  final ValueChanged<TaskItem> onSave;

  const AddEditTaskSheet({
    super.key,
    this.existingTask,
    required this.onSave,
  });

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  final TextEditingController _subTaskController = TextEditingController();

  late TaskCategory _category;
  late TaskPriority _priority;
  DateTime? _dueDate;
  late List<SubTask> _subTasks;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descController = TextEditingController(text: task?.description ?? '');
    _category = task?.category ?? TaskCategory.work;
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate;
    _subTasks = List<SubTask>.from(task?.subTasks ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _subTaskController.dispose();
    super.dispose();
  }

  void _addSubTask() {
    final text = _subTaskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subTasks.add(
        SubTask(
          id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
          title: text,
        ),
      );
      _subTaskController.clear();
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final existing = widget.existingTask;
    final task = TaskItem(
      id: existing?.id ?? 'task_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      dueDate: _dueDate,
      isCompleted: existing?.isCompleted ?? false,
      isPinned: existing?.isPinned ?? false,
      createdAt: existing?.createdAt ?? DateTime.now(),
      subTasks: _subTasks,
    );

    widget.onSave(task);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.nightMilkyMuted : AppColors.darkMilkyMuted;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.existingTask == null ? 'إضافة مهمة جديدة' : 'تعديل المهمة',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              autofocus: widget.existingTask == null,
              decoration: const InputDecoration(
                labelText: 'عنوان المهمة',
                hintText: 'مثال: إنهاء العرض التقديمي',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'ملاحظات إضافية (اختياري)',
                hintText: 'أضف تفاصيل أو خطوات سريعة...',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'التصنيف',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TaskCategory.values.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  avatar: Icon(
                    cat.icon,
                    size: 16,
                    color: selected ? cs.onPrimary : cs.onSurface,
                  ),
                  label: Text(cat.label),
                  selected: selected,
                  selectedColor: cs.primary,
                  labelStyle: TextStyle(
                    color: selected ? cs.onPrimary : cs.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  backgroundColor: cs.surfaceContainerHighest,
                  side: BorderSide(color: cs.outline),
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'الأولوية',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: TaskPriority.values.map((prio) {
                final selected = _priority == prio;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _priority = prio),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? prio.color.withValues(alpha: 0.16)
                              : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? prio.color : cs.outline,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            prio.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: selected ? prio.color : cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      side: BorderSide(color: cs.outline),
                    ),
                    icon: const Icon(Icons.calendar_month_rounded, size: 18),
                    label: Text(
                      _dueDate == null
                          ? 'تحديد موعد الاستحقاق'
                          : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                    ),
                  ),
                ),
                if (_dueDate != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => setState(() => _dueDate = null),
                    icon: Icon(Icons.close_rounded, color: muted),
                    tooltip: 'إزالة التاريخ',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'المهام الفرعية',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subTaskController,
                    onSubmitted: (_) => _addSubTask(),
                    decoration: const InputDecoration(
                      hintText: 'أضف خطوة فرعية...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _addSubTask,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            if (_subTasks.isNotEmpty) ...[
              const SizedBox(height: 8),
              ..._subTasks.asMap().entries.map((entry) {
                final idx = entry.key;
                final sub = entry.value;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.subdirectory_arrow_left_rounded,
                    size: 18,
                    color: muted,
                  ),
                  title: Text(sub.title, style: const TextStyle(fontSize: 13.5)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    onPressed: () => setState(() => _subTasks.removeAt(idx)),
                  ),
                );
              }),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  widget.existingTask == null ? 'حفظ المهمة' : 'تحديث المهمة',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
