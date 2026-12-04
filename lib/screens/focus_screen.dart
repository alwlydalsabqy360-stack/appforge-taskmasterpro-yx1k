import 'dart:async';
import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';

enum FocusMode {
  focus('تركيز', 25),
  breakTime('استراحة', 5);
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
  late int _seconds;
  Timer? _timer;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _seconds = _mode.minutes * 60;
  }

  void _toggleTimer() {
    if (_isActive) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() {
          if (_seconds > 0) {
            _seconds--;
          } else {
            _timer?.cancel();
            _isActive = false;
            if (_mode == FocusMode.focus) widget.controller.incrementFocusSession();
          }
        });
      });
    }
    setState(() => _isActive = !_isActive);
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_seconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_mode.label, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Text('$mins:$secs', style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _toggleTimer,
              child: Text(_isActive ? 'إيقاف' : 'بدء'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}