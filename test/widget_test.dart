import 'package:flutter_test/flutter_test.dart';
import 'package:milky_tasks_flutter_app/models/task_model.dart';

void main() {
  test('TaskItem serialization round-trip preserves fields', () {
    final now = DateTime(2026, 12, 5, 10, 30);
    final task = TaskItem(
      id: 't1',
      title: 'اختبار المهمة',
      description: 'تفاصيل تجريبية',
      category: TaskCategory.work,
      priority: TaskPriority.high,
      dueDate: now,
      isPinned: true,
      createdAt: now,
      subTasks: const [
        SubTask(id: 's1', title: 'خطوة 1', isCompleted: true),
      ],
    );

    final json = task.toJson();
    final restored = TaskItem.fromJson(json);

    expect(restored.id, task.id);
    expect(restored.title, task.title);
    expect(restored.category, TaskCategory.work);
    expect(restored.priority, TaskPriority.high);
    expect(restored.isPinned, true);
    expect(restored.subTasks.length, 1);
    expect(restored.subTasks.first.isCompleted, true);
  });
}
