import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import 'task_card.dart';
import '../screens/task_detail_screen.dart';

/// ListView widget for displaying a list of tasks
class TaskListView extends StatelessWidget {
  final List<Task> tasks;

  const TaskListView({
    super.key,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Provider.of<TaskProvider>(context, listen: false).loadTasks();
      },
      child: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskCard(
            task: task,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskDetailScreen(taskId: task.id!),
                ),
              );
            },
            onComplete: () async {
              final taskProvider =
                  Provider.of<TaskProvider>(context, listen: false);
              
              if (task.isCompleted) {
                await taskProvider.uncompleteTask(task.id!);
              } else {
                await taskProvider.completeTask(task.id!);
              }

              if (context.mounted && taskProvider.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(taskProvider.error!)),
                );
                taskProvider.clearError();
              }
            },
            onDelete: () async {
              final taskProvider =
                  Provider.of<TaskProvider>(context, listen: false);
              
              final success = await taskProvider.deleteTask(task.id!);

              if (context.mounted) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Task deleted')),
                  );
                } else if (taskProvider.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(taskProvider.error!)),
                  );
                  taskProvider.clearError();
                }
              }
            },
          );
        },
      ),
    );
  }
}
