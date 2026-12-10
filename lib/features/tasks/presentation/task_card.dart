import 'package:flutter/material.dart';

import '../domain/task.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, required this.onTap});

  final Task task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          semanticLabel: task.isCompleted ? 'Completada' : 'Pendiente',
        ),
        title: Text(task.title),
        subtitle: Text('Prioridad: ${task.priority}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
