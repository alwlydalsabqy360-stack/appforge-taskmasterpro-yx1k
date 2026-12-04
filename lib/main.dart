import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const TaskMasterProApp());
}

class TaskItem {
  final String id;
  String title;
  String category;
  bool completed;
  String priority;

  TaskItem({
    required this.id,
    required this.title,
    required this.category,
    this.completed = false,
    this.priority = 'متوسطة',
  });
}

class TaskMasterProApp extends StatelessWidget {
  const TaskMasterProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(      title: 'إنجاز المهام الاحترافي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050507),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.dark,
          primary: const Color(0xFF0EA5E9),
          surface: const Color(0xFF111118),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: TaskMasterHomeScreen(),
      ),
    );
  }
}

class TaskMasterHomeScreen extends StatefulWidget {
  const TaskMasterHomeScreen({super.key});

  @override
  State<TaskMasterHomeScreen> createState() => _TaskMasterHomeScreenState();
}

class _TaskMasterHomeScreenState extends State<TaskMasterHomeScreen> {
  String _selectedCategory = 'الكل';
  String _searchQuery = '';
  int _pomodoroSeconds = 25 * 60;
  bool _timerRunning = false;
  Timer? _timer;

  final List<TaskItem> _tasks = [
    TaskItem(id: '1', title: 'مراجعة التصميم النهائي لواجهة التطبيق', category: 'العمل', completed: true, priority: 'عالية'),
    TaskItem(id: '2', title: 'إطلاق بناء APK السحابي للإصدار الجديد', category: 'عاجل', completed: true, priority: 'عالية'),
    TaskItem(id: '3', title: 'تجهيز عرض المشروع للعميل ومراجعة الميزات', category: 'العمل', completed: false, priority: 'متوسطة'),
    TaskItem(id: '4', title: 'جلسة قراءة هندسة البرمجيات (20 صفحة)', category: 'شخصي', completed: false, priority: 'منخفضة'),
  ];

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
    } else {
      // محاكاة إشعار عند بدء المؤقت
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔔 بدأ مؤقت التركيز! ركز على مهمتك الآن.'),
          backgroundColor: Color(0xFF0EA5E9),
          duration: Duration(seconds: 2),
        ),
      );
      
      setState(() => _timerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_pomodoroSeconds > 0) {
          setState(() => _pomodoroSeconds--);
        } else {
          t.cancel();
          setState(() => _timerRunning = false);
          _showTimerFinishedDialog();
        }
      });
    }
  }

  void _showTimerFinishedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('انتهى الوقت!'),
        content: const Text('لقد أتممت جلسة التركيز بنجاح. خذ قسطاً من الراحة.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً'))
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    int mins = totalSeconds ~/ 60;
    int secs = totalSeconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  void _showTaskSheet({TaskItem? task}) {
    final controller = TextEditingController(text: task?.title ?? '');
    String category = task?.category ?? 'العمل';
    String priority = task?.priority ?? 'متوسطة';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111118),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(right: 20, left: 20, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task == null ? 'إضافة مهمة جديدة' : 'تعديل المهمة', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'ما الذي تخطط لإنجازه؟',
                  filled: true,
                  fillColor: const Color(0xFF1E1E2A),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              const Text('الفئة:', style: TextStyle(color: Colors.grey)),
              Wrap(
                spacing: 8,
                children: ['العمل', 'شخصي', 'عاجل'].map((cat) => ChoiceChip(
                  label: Text(cat),
                  selected: category == cat,
                  onSelected: (_) => setSheetState(() => category = cat),
                )).toList(),
              ),
              const SizedBox(height: 16),
              const Text('الأولوية:', style: TextStyle(color: Colors.grey)),
              Wrap(
                spacing: 8,
                children: ['عالية', 'متوسطة', 'منخفضة'].map((prio) => ChoiceChip(
                  label: Text(prio),
                  selected: priority == prio,
                  onSelected: (_) => setSheetState(() => priority = prio),
                )).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: () {
                    if (controller.text.isNotEmpty) {
                      setState(() {
                        if (task == null) {
                          _tasks.insert(0, TaskItem(id: DateTime.now().toString(), title: controller.text, category: category, priority: priority));
                        } else {
                          task.title = controller.text;
                          task.category = category;
                          task.priority = priority;
                        }
                      });
                      Navigator.pop(ctx);
                    }
                  },
                  style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: Text(task == null ? 'حفظ المهمة' : 'تحديث المهمة', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = _tasks.where((t) => t.completed).length;
    final totalCount = _tasks.length;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    final filteredTasks = _tasks.where((t) {
      final matchesCategory = _selectedCategory == 'الكل' || t.category == _selectedCategory;
      final matchesSearch = t.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskSheet(),
        backgroundColor: const Color(0xFF0EA5E9),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: const Color(0xFF050507),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF050507)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('مستوى الإنتاجية اليومي', style: TextStyle(color: Colors.grey, fontSize: 14)),
                        const Text('جيد جداً', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('أنجزت $completedCount من $totalCount مهام', style: const TextStyle(color: Color(0xFF0EA5E9), fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80, height: 80,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.white10,
                            color: const Color(0xFF0EA5E9),
                          ),
                        ),
                        Text('${(progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111118),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: Colors.amber, size: 28),
                            const SizedBox(width: 12),
                            Text(_formatTime(_pomodoroSeconds), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: _toggleTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _timerRunning ? Colors.redAccent : const Color(0xFF0EA5E9),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(_timerRunning ? 'إيقاف' : 'بدء التركيز'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مهمة...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFF111118),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['الكل', 'العمل', 'شخصي', 'عاجل'].map((cat) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (s) => setState(() => _selectedCategory = cat),
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(delegate: SliverChildBuilderDelegate(
            (ctx, i) {
              final task = filteredTasks[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF111118),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Checkbox(
                    value: task.completed,
                    activeColor: Colors.green,
                    onChanged: (v) => setState(() => task.completed = v!),
                  ),
                  title: Text(task.title, style: TextStyle(
                    decoration: task.completed ? TextDecoration.lineThrough : null,
                    color: task.completed ? Colors.grey : Colors.white,
                    fontWeight: FontWeight.w500,
                  )),
                  subtitle: Row(
                    children: [
                      Text(task.category, style: const TextStyle(fontSize: 12, color: Color(0xFF0EA5E9))),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4)),
                        child: Text(task.priority, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.grey), onPressed: () => _showTaskSheet(task: task)),
                      IconButton(icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent), onPressed: () => setState(() => _tasks.remove(task))),
                    ],
                  ),
                ),
              );
            },
            childCount: filteredTasks.length,
          )),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}
