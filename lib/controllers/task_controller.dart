import 'package:flutter/material.dart';
import '../models/task_model.dart';

enum TaskStatusFilter {
  all('الكل'),
  today('اليوم'),
  pending('قيد التنفيذ'),
  completed('المكتملة');

  final String label;
  const TaskStatusFilter(this.label);
}

class TaskController extends ChangeNotifier {
  List<TaskItem> _tasks = [];
  TaskStatusFilter _statusFilter = TaskStatusFilter.all;
  TaskCategory? _categoryFilter;
  String _searchQuery = '';
  bool _isDarkMode = false;
  int _completedFocusSessions = 0;
  bool _isLoaded = false;
  
  // Settings State
  Locale _locale = const Locale('ar');
  bool _notificationsEnabled = true;
  bool _permissionGranted = false;

  List<TaskItem> get allTasks => List.unmodifiable(_tasks);
  TaskStatusFilter get statusFilter => _statusFilter;
  TaskCategory? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;
  bool get isDarkMode => _isDarkMode;
  int get completedFocusSessions => _completedFocusSessions;
  bool get isLoaded => _isLoaded;
  Locale get locale => _locale;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get permissionGranted => _permissionGranted;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get todayCount => _tasks.where((t) => t.isDueToday && !t.isCompleted).length;

  double get completionRate => _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;

  List<TaskItem> get filteredTasks {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _tasks.where((task) {
      if (_categoryFilter != null && task.category != _categoryFilter) return false;
      switch (_statusFilter) {
        case TaskStatusFilter.all: break;
        case TaskStatusFilter.today: if (!task.isDueToday) return false; break;
        case TaskStatusFilter.pending: if (task.isCompleted) return false; break;
        case TaskStatusFilter.completed: if (!task.isCompleted) return false; break;
      }
      if (query.isNotEmpty) {
        if (!task.title.toLowerCase().contains(query) && !task.description.toLowerCase().contains(query)) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return filtered;
  }

  void loadInitialData() {
    _tasks = _defaultSampleTasks();
    _isLoaded = true;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void requestNotificationPermission() {
    // محاكاة طلب الإذن
    _permissionGranted = true;
    _notificationsEnabled = true;
    notifyListeners();
  }

  void setStatusFilter(TaskStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void setCategoryFilter(TaskCategory? category) {
    _categoryFilter = _categoryFilter == category ? null : category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addTask(TaskItem task) {
    _tasks.insert(0, task);
    notifyListeners();
  }

  void toggleTaskCompletion(String taskId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  void incrementFocusSession() {
    _completedFocusSessions++;
    notifyListeners();
  }

  List<TaskItem> _defaultSampleTasks() {
    final now = DateTime.now();
    return [
      TaskItem(
        id: '1',
        title: 'مراجعة خطة المشروع',
        description: 'تحديد الأولويات الأسبوعية',
        category: TaskCategory.work,
        priority: TaskPriority.high,
        dueDate: now,
        isPinned: true,
        createdAt: now,
      ),
      TaskItem(
        id: '2',
        title: 'شراء مستلزمات المنزل',
        category: TaskCategory.shopping,
        priority: TaskPriority.medium,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
