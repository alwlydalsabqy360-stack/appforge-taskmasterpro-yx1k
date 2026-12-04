import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  static const String _tasksKey = 'milky_tasks_data_v1';
  static const String _themeKey = 'milky_tasks_dark_mode_v1';
  static const String _focusSessionsKey = 'milky_tasks_focus_sessions_v1';

  List<TaskItem> _tasks = [];
  TaskStatusFilter _statusFilter = TaskStatusFilter.all;
  TaskCategory? _categoryFilter;
  String _searchQuery = '';
  bool _isDarkMode = false;
  int _completedFocusSessions = 0;
  bool _isLoaded = false;

  List<TaskItem> get allTasks => List.unmodifiable(_tasks);
  TaskStatusFilter get statusFilter => _statusFilter;
  TaskCategory? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;
  bool get isDarkMode => _isDarkMode;
  int get completedFocusSessions => _completedFocusSessions;
  bool get isLoaded => _isLoaded;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get todayCount => _tasks.where((t) => t.isDueToday && !t.isCompleted).length;
  int get highPriorityPendingCount => _tasks
      .where((t) => !t.isCompleted && t.priority == TaskPriority.high)
      .length;

  double get completionRate =>
      _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;

  List<TaskItem> get filteredTasks {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _tasks.where((task) {
      if (_categoryFilter != null && task.category != _categoryFilter) {
        return false;
      }

      switch (_statusFilter) {
        case TaskStatusFilter.all:
          break;
        case TaskStatusFilter.today:
          if (!task.isDueToday) return false;
          break;
        case TaskStatusFilter.pending:
          if (task.isCompleted) return false;
          break;
        case TaskStatusFilter.completed:
          if (!task.isCompleted) return false;
          break;
      }

      if (query.isNotEmpty) {
        final inTitle = task.title.toLowerCase().contains(query);
        final inDesc = task.description.toLowerCase().contains(query);
        if (!inTitle && !inDesc) return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      if (a.priority.index != b.priority.index) {
        return a.priority.index.compareTo(b.priority.index);
      }
      return b.createdAt.compareTo(a.createdAt);
    });

    return filtered;
  }

  Future<void> loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    _completedFocusSessions = prefs.getInt(_focusSessionsKey) ?? 0;

    final rawTasks = prefs.getString(_tasksKey);
    if (rawTasks != null && rawTasks.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTasks) as List<dynamic>;
        _tasks = decoded
            .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _tasks = _defaultSampleTasks();
      }
    } else {
      _tasks = _defaultSampleTasks();
      await _saveTasks();
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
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

  Future<void> addTask(TaskItem task) async {
    _tasks.insert(0, task);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> updateTask(TaskItem updated) async {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tasks[index] = updated;
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final current = _tasks[index];
      _tasks[index] = current.copyWith(isCompleted: !current.isCompleted);
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> toggleSubTask(String taskId, String subTaskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;

    final task = _tasks[index];
    final updatedSubs = task.subTasks.map((sub) {
      if (sub.id == subTaskId) {
        return sub.copyWith(isCompleted: !sub.isCompleted);
      }
      return sub;
    }).toList();

    _tasks[index] = task.copyWith(subTasks: updatedSubs);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> togglePin(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final current = _tasks[index];
      _tasks[index] = current.copyWith(isPinned: !current.isPinned);
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> clearCompleted() async {
    _tasks.removeWhere((t) => t.isCompleted);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> incrementFocusSession() async {
    _completedFocusSessions++;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_focusSessionsKey, _completedFocusSessions);
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, encoded);
  }

  List<TaskItem> _defaultSampleTasks() {
    final now = DateTime.now();
    return [
      TaskItem(
        id: 'sample_1',
        title: 'مراجعة خطة المشروع الأسبوعية',
        description: 'تحديد الأولويات وتوزيع المهام على الفريق قبل اجتماع الظهيرة.',
        category: TaskCategory.work,
        priority: TaskPriority.high,
        dueDate: now,
        isPinned: true,
        createdAt: now.subtract(const Duration(hours: 3)),
        subTasks: const [
          SubTask(id: 's1', title: 'مراجعة جدول التسليم', isCompleted: true),
          SubTask(id: 's2', title: 'تحديث قائمة المتطلبات', isCompleted: false),
          SubTask(id: 's3', title: 'إرسال الملخص للفريق', isCompleted: false),
        ],
      ),
      TaskItem(
        id: 'sample_2',
        title: 'جلسة قراءة وتعلّم لمدة 30 دقيقة',
        description: 'استكمال الفصل الثالث من كتاب التصميم المعماري للتطبيقات.',
        category: TaskCategory.study,
        priority: TaskPriority.medium,
        dueDate: now,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      TaskItem(
        id: 'sample_3',
        title: 'المشي السريع وشرب 2 لتر ماء',
        description: 'نشاط مسائي خفيف للحفاظ على التركيز والحيوية.',
        category: TaskCategory.health,
        priority: TaskPriority.low,
        dueDate: now.add(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      TaskItem(
        id: 'sample_4',
        title: 'تجهيز قائمة المستلزمات المنزلية',
        description: 'قهوة مختصة، فواكه طازجة، ومستلزمات المكتب.',
        category: TaskCategory.shopping,
        priority: TaskPriority.low,
        isCompleted: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
