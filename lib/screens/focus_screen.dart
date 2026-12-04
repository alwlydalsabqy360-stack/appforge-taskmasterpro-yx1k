import 'dart:async';
import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';

enum FocusMode {
  focus('تركيز عميق', 25),
  shortBreak('استراحة قصيرة', 5),
  longBreak('استراحة طويلة', 15);

  final String label;
  final int minutes;
  const FocusMode(this.label, this.minutes);
}

class FocusScreen extends StatefulWidget {
  final TaskController controller;

  const FocusScreen({super.key, required this.controller});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  FocusMode _mode = FocusMode.focus;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;
  String? _selectedTaskId;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _mode.minutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _switchMode(FocusMode mode) {
    _timer?.cancel();
    setState(() {
      _mode = mode;
      _isRunning = false;
      _remainingSeconds = mode.minutes * 60;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _isRunning = false;
          _remainingSeconds = _mode.minutes * 60;
        });
        if (_mode == FocusMode.focus) {
          widget.controller.incrementFocusSession();
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _mode == FocusMode.focus
                    ? 'أحسنت! اكتملت جلسة التركيز.'
                    : 'انتهت الاستراحة، حان وقت العودة للإنجاز.',
              ),
            ),
          );
        }
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _mode.minutes * 60;
    });
  }

  String _formatClock(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.nightMilkyMuted : AppColors.darkMilkyMuted;
    final pendingTasks =
        widget.controller.allTasks.where((t) => !t.isCompleted).toList();

    final totalModeSeconds = _mode.minutes * 60;
    final progress = totalModeSeconds == 0
        ? 0.0
        : (_remainingSeconds / totalModeSeconds).clamp(0.0, 1.0);

    TaskItem? activeTask;
    if (_selectedTaskId != null) {
      for (final t in pendingTasks) {
        if (t.id == _selectedTaskId) {
          activeTask = t;
          break;
        }
      }
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مؤقت التركيز',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'جلسات منجزة اليوم: ${widget.controller.completedFocusSessions}',
                style: TextStyle(fontSize: 13.5, color: muted),
              ),
              const SizedBox(height: 20),
              Row(
                children: FocusMode.values.map((m) {
                  final selected = _mode == m;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(child: Text(m.label)),
                        selected: selected,
                        selectedColor: cs.primary,
                        backgroundColor: cs.surface,
                        side: BorderSide(
                          color: selected ? cs.primary : cs.outline,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? cs.onPrimary : cs.onSurface,
                        ),
                        onSelected: (_) => _switchMode(m),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 240,
                  height: 240,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.outline, width: 1.5),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: cs.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formatClock(_remainingSeconds),
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _mode.label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _resetTimer,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      side: BorderSide(color: cs.outline),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('إعادة'),
                  ),
                  const SizedBox(width: 14),
                  FilledButton.icon(
                    onPressed: _toggleTimer,
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(
                      _isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      _isRunning ? 'إيقاف مؤقت' : 'ابدأ الآن',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'اربط الجلسة بمهمة',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              if (pendingTasks.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cs.outline),
                  ),
                  child: Text(
                    'لا توجد مهام قيد التنفيذ حالياً.',
                    style: TextStyle(color: muted, fontSize: 13.5),
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: activeTask?.id,
                  hint: const Text('اختر مهمة للتركيز عليها'),
                  decoration: const InputDecoration(),
                  items: pendingTasks
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t.id,
                          child: Text(
                            t.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedTaskId = val),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
