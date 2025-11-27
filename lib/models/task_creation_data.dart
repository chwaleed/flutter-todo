import 'package:flutter/material.dart';
import 'task.dart';
import '../services/validation_service.dart';

/// Data model for task creation
/// 
/// Contains all fields needed to create a new task:
/// - title: Required task title
/// - description: Optional multi-line description
/// - dueDate: Optional due date
/// - dueTime: Optional due time
/// - priority: Task priority (defaults to medium)
/// - category: Task category (defaults to 'Other')
class TaskCreationData {
  final String title;
  final String description;
  final DateTime? dueDate;
  final TimeOfDay? dueTime;
  final TaskPriority priority;
  final String category;

  const TaskCreationData({
    required this.title,
    this.description = '',
    this.dueDate,
    this.dueTime,
    this.priority = TaskPriority.medium,
    this.category = 'Other',
  });

  /// Validates the task creation data
  /// 
  /// Returns a ValidationResult indicating whether the data is valid
  /// and providing an error message if not.
  ValidationResult validate() {
    return ValidationService.validateTaskCreation(
      title: title,
      description: description,
      dueDate: dueDate,
    );
  }

  /// Creates a copy with updated fields
  TaskCreationData copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TimeOfDay? dueTime,
    TaskPriority? priority,
    String? category,
  }) {
    return TaskCreationData(
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      priority: priority ?? this.priority,
      category: category ?? this.category,
    );
  }

  /// Converts to a Task object
  /// 
  /// Combines dueDate and dueTime into a single DateTime for dueTime field
  Task toTask() {
    DateTime? combinedDueTime;
    if (dueDate != null && dueTime != null) {
      combinedDueTime = DateTime(
        dueDate!.year,
        dueDate!.month,
        dueDate!.day,
        dueTime!.hour,
        dueTime!.minute,
      );
    }

    final now = DateTime.now();
    return Task(
      title: title,
      description: description.isEmpty ? null : description,
      dueDate: dueDate,
      dueTime: combinedDueTime,
      priority: priority,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TaskCreationData) return false;

    return title == other.title &&
        description == other.description &&
        dueDate == other.dueDate &&
        dueTime == other.dueTime &&
        priority == other.priority &&
        category == other.category;
  }

  @override
  int get hashCode => Object.hash(
        title,
        description,
        dueDate,
        dueTime,
        priority,
        category,
      );
}
