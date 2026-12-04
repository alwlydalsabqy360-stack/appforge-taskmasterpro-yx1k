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

  TaskItem({
    required this.id,
    required this.title,
    required this.category,
    this.completed = false,
  });
}

class TaskMasterProApp extends StatelessWidget {
  const TaskMasterProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إنجاز المهام الاحترافي',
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
    TaskItem(id: '1', title: 'مراجعة التصميم النهائي لواجهة التطبيق', category: 'العمل', completed: true),
    TaskItem(id: '2', title: 'إطلاق بناء APK السحابي للإصدار الجديد', category: 'عاجل', completed: true),
    TaskItem(id: '3', title: 'تجهيز عرض المشروع للعميل ومراجعة الميزات', category: 'العمل', completed: false),
    TaskItem(id: '4', title: 'جلسة قراءة هندسة البرمجيات (20 صفحة)', category: 'شخصي', completed: false),
  ];

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
    } else {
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

  void _showAddTaskSheet() {
    final controller = TextEditingController();
    String category = 'العمل';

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
              const Text('إضافة مهمة جديدة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
              Wrap(
                spacing: 8,
                children: ['العمل', 'شخصي', 'عاجل'].map((cat) => ChoiceChip(
                  label: Text(cat),
                  selected: category == cat,
                  onSelected: (_) => setSheetState(() => category = cat),
                )).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: () {
                    if (controller.text.isNotEmpty) {
                      setState(() => _tasks.insert(0, TaskItem(id: DateTime.now().toString(), title: controller.text, category: category)));
                      Navigator.pop(ctx);
                    }
                  },
                  style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text('حفظ المهمة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
        onPressed: _showAddTaskSheet,
        backgroundColor: const Color(0xFF0EA5E9),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('مستوى الإنتاجية اليومي', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            Text(progress > 0.7 ? 'ممتاز جداً' : 'جيد جداً', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.timer_outlined, color: Colors.amber),
                              const SizedBox(width: 10),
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
                          )
                        ],
                      ),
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
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مهمة...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFF111118),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF1E1E2A))),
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
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, index) {
                final task = filteredTasks[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111118),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF1E1E2A)),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => task.completed = !task.completed),
                        child: Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(
                            color: task.completed ? Colors.green : Colors.transparent,
                            border: Border.all(color: task.completed ? Colors.green : const Color(0xFF0EA5E9), width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: task.completed ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(task.title, style: TextStyle(
                              fontSize: 15, 
                              fontWeight: FontWeight.w600,
                              decoration: task.completed ? TextDecoration.lineThrough : null,
                              color: task.completed ? Colors.grey : Colors.white,
                            )),
                            Text(task.category, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                        onPressed: () => setState(() => _tasks.removeWhere((t) => t.id == task.id)),
                      )
                    ],
                  ),
                );
              },
              childCount: filteredTasks.length,
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }
}
