import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/subtask.dart';
import '../theme/app_theme.dart';

/// Utility class for calculating task progress and selecting progress colors.
/// 
/// Provides methods to:
/// - Calculate completion percentage based on subtasks
/// - Select appropriate color based on progress level
class ProgressCalculator {
  // Prevent instantiation
  ProgressCalculator._();

  /// Calculate the completion percentage for a task.
  /// 
  /// If the task has subtasks:
  /// - Returns (completedSubtasks / totalSubtasks) * 100
  /// 
  /// If the task has no subtasks:
  /// - Returns 100.0 if task is completed
  /// - Returns 0.0 if task is not completed
  /// 
  /// [task] - The task to calculate progress for
  /// [subtasks] - List of subtasks for this task
  static double calculatePercentage(Task task, List<Subtask> subtasks) {
    if (subtasks.isEmpty) {
      return task.isCompleted ? 100.0 : 0.0;
    }

    final completedCount = subtasks.where((s) => s.isCompleted).length;
    return (completedCount / subtasks.length) * 100.0;
  }

  /// Get the appropriate color for a progress percentage.
  /// 
  /// Color thresholds:
  /// - 0-50%: Yellow (#FDC453) - progressLow
  /// - 51-99%: Blue (#5E92F3) - progressMedium
  /// - 100%: Teal (#4FD2C2) - progressHigh
  /// 
  /// [percentage] - Progress percentage (0-100)
  static Color getProgressColor(double percentage) {
    if (percentage >= 100.0) {
      return AppTheme.progressHigh;
    } else if (percentage > 50.0) {
      return AppTheme.progressMedium;
    } else {
      return AppTheme.progressLow;
    }
  }
}
