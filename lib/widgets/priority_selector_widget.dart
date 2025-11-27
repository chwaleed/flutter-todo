import 'package:flutter/material.dart';
import '../models/task.dart';

class PrioritySelectorWidget extends StatelessWidget {
  final TaskPriority selectedPriority;
  final Function(TaskPriority) onChanged;

  const PrioritySelectorWidget({
    super.key,
    required this.selectedPriority,
    required this.onChanged,
  });

  Color getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return const Color(0xFFEF4444); // Red
      case TaskPriority.medium:
        return const Color(0xFFF59E0B); // Orange
      case TaskPriority.low:
        return const Color(0xFF3B82F6); // Blue
    }
  }

  IconData getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.priority_high;
      case TaskPriority.medium:
        return Icons.remove;
      case TaskPriority.low:
        return Icons.arrow_downward;
    }
  }

  String getPriorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<TaskPriority>(
      value: selectedPriority,
      decoration: InputDecoration(
        labelText: 'Priority',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
      ),
      items: TaskPriority.values.map((priority) {
        return DropdownMenuItem<TaskPriority>(
          value: priority,
          child: Row(
            children: [
              Icon(
                getPriorityIcon(priority),
                color: getPriorityColor(priority),
                size: 20,
              ),
              const SizedBox(width: 8),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: getPriorityColor(priority),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                getPriorityLabel(priority),
                style: TextStyle(
                  color: getPriorityColor(priority),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (TaskPriority? newValue) {
        if (newValue != null) {
          onChanged(newValue);
        }
      },
    );
  }
}
