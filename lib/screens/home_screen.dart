import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';

class HomeScreen extends StatelessWidget {
  final TaskController controller;
  const HomeScreen({super.key, required this.controller});

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final isAr = controller.locale.languageCode == 'ar';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAr ? 'الإعدادات' : 'Settings',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E)),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.indigo.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.notifications_active_outlined, color: Colors.indigo),
                      title: Text(isAr ? 'أذونات التنبيهات' : 'Notification Permissions'),
                      subtitle: Text(controller.permissionGranted 
                        ? (isAr ? 'مسموح به' : 'Granted') 
                        : (isAr ? 'اضغط للتفعيل' : 'Tap to enable')),
                      trailing: controller.permissionGranted 
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : ElevatedButton(
                            onPressed: () => controller.requestNotificationPermission(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text(isAr ? 'تفعيل' : 'Enable'),
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: Text(isAr ? 'التنبيهات الذكية' : 'Smart Notifications'),
                    subtitle: Text(isAr ? 'تلقي إشعارات المهام' : 'Receive task alerts'),
                    value: controller.notificationsEnabled,
                    activeColor: Colors.indigo,
                    onChanged: (val) => controller.toggleNotifications(val),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(isAr ? 'اللغة' : 'Language'),
                    trailing: DropdownButton<String>(
                      underline: const SizedBox(),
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
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isAr ? 'مهامي الحليبية' : 'Milky Tasks',
          style: const TextStyle(color: Color(0xFF1A1C1E), fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(controller.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: Colors.indigo),
            onPressed: () => controller.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.indigo),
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
                prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => controller.setSearchQuery(v),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text(isAr ? 'لا توجد مهام' : 'No tasks found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            activeColor: Colors.indigo,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            onChanged: (_) => controller.toggleTaskCompletion(task.id),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              color: task.isCompleted ? Colors.grey : const Color(0xFF1A1C1E),
                            ),
                          ),
                          subtitle: Text(task.category.label, style: const TextStyle(fontSize: 12)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                            onPressed: () => controller.deleteTask(task.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () {
          controller.addTask(TaskItem(
            id: DateTime.now().toString(),
            title: isAr ? 'مهمة جديدة' : 'New Task',
            createdAt: DateTime.now(),
          ));
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
