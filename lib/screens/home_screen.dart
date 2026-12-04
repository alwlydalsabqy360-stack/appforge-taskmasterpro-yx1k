import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';

class HomeScreen extends StatelessWidget {
  final TaskController controller;
  const HomeScreen({super.key, required this.controller});

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final isAr = controller.locale.languageCode == 'ar';
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr ? 'الإعدادات' : 'Settings',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(isAr ? 'التنبيهات' : 'Notifications'),
                    subtitle: Text(isAr ? 'تلقي إشعارات المهام' : 'Receive task notifications'),
                    value: controller.notificationsEnabled,
                    onChanged: (val) => controller.toggleNotifications(val),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(isAr ? 'اللغة' : 'Language'),
                    trailing: DropdownButton<String>(
                      value: controller.locale.languageCode,
                      items: const [
                        DropdownMenuItem(value: 'ar', child: Text('العربية')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.setLocale(Locale(val));
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = controller.filteredTasks;
    final isAr = controller.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAr ? 'مهامي اليومية' : 'Daily Tasks'),
        actions: [
          IconButton(
            icon: Icon(controller.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => controller.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _showSettings(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: isAr ? 'بحث عن مهمة...' : 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => controller.setSearchQuery(v),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text(isAr ? 'لا توجد مهام' : 'No tasks found'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return ListTile(
                        leading: Checkbox(
                          value: task.isCompleted,
                          onChanged: (_) => controller.toggleTaskCompletion(task.id),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        subtitle: Text(task.category.label),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => controller.deleteTask(task.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          controller.addTask(TaskItem(
            id: DateTime.now().toString(),
            title: isAr ? 'مهمة جديدة' : 'New Task',
            createdAt: DateTime.now(),
          ));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}