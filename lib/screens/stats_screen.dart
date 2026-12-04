import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';

class StatsScreen extends StatelessWidget {
  final TaskController controller;
  const StatsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإحصائيات')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildStatCard('إجمالي المهام', '${controller.totalCount}', Colors.blue),
            _buildStatCard('المهام المكتملة', '${controller.completedCount}', Colors.green),
            _buildStatCard('جلسات التركيز', '${controller.completedFocusSessions}', Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        title: Text(title),
        trailing: Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      ),
    );
  }
}