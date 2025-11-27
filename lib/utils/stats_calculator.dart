import '../models/task.dart';
import '../models/subtask.dart';

/// Data class representing task statistics for the dashboard.
class TaskStats {
  /// Count of ongoing (incomplete, not overdue) tasks
  final int ongoing;

  /// Count of in-process tasks (have some but not all subtasks completed)
  final int inProcess;

  /// Count of completed tasks
  final int completed;

  /// Count of canceled/overdue tasks (incomplete and past due date)
  final int canceled;

  const TaskStats({
    required this.ongoing,
    required this.inProcess,
    required this.completed,
    required this.canceled,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TaskStats) return false;
    return ongoing == other.ongoing &&
        inProcess == other.inProcess &&
        completed == other.completed &&
        canceled == other.canceled;
  }

  @override
  int get hashCode => Object.hash(ongoing, inProcess, completed, canceled);

  @override
  String toString() =>
      'TaskStats(ongoing: $ongoing, inProcess: $inProcess, completed: $completed, canceled: $canceled)';
}

/// Utility class for calculating task statistics.
/// 
/// Provides methods to count tasks by their status:
/// - Ongoing: incomplete tasks that are not overdue
/// - In Process: incomplete tasks with at least one completed subtask but not all
/// - Completed: tasks marked as completed
/// - Canceled/Overdue: incomplete tasks with due date in the past
class StatsCalculator {
  // Prevent instantiation
  StatsCalculator._();

  /// Calculate all task statistics at once.
  /// 
  /// [tasks] - List of all tasks
  /// [subtasksMap] - Map of task ID to list of subtasks for that task
  /// [now] - Optional DateTime for testing, defaults to DateTime.now()
  static TaskStats calculate(
    List<Task> tasks,
    Map<int, List<Subtask>> subtasksMap, {
    DateTime? now,
  }) {
    return TaskStats(
      ongoing: countOngoing(tasks, subtasksMap, now: now),
      inProcess: countInProcess(tasks, subtasksMap),
      completed: countCompleted(tasks),
      canceled: countCanceled(tasks, now: now),
    );
  }

  /// Count ongoing tasks.
  /// 
  /// Ongoing tasks are:
  /// - Not completed (isCompleted == false)
  /// - Not overdue (dueDate is null or not in the past)
  /// - Not in process (don't have partial subtask completion)
  static int countOngoing(
    List<Task> tasks,
    Map<int, List<Subtask>> subtasksMap, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final today = DateTime(currentTime.year, currentTime.month, currentTime.day);

    return tasks.where((task) {
      if (task.isCompleted) return false;

      // Check if overdue
      if (task.dueDate != null) {
        final dueDay = DateTime(
          task.dueDate!.year,
          task.dueDate!.month,
          task.dueDate!.day,
        );
        if (dueDay.isBefore(today)) return false;
      }

      // Check if in process (has partial subtask completion)
      final subtasks = subtasksMap[task.id] ?? [];
      if (subtasks.isNotEmpty) {
        final completedCount = subtasks.where((s) => s.isCompleted).length;
        if (completedCount > 0 && completedCount < subtasks.length) {
          return false;
        }
      }

      return true;
    }).length;
  }

  /// Count in-process tasks.
  /// 
  /// In-process tasks are:
  /// - Not completed (isCompleted == false)
  /// - Have at least one completed subtask
  /// - Don't have all subtasks completed
  static int countInProcess(
    List<Task> tasks,
    Map<int, List<Subtask>> subtasksMap,
  ) {
    return tasks.where((task) {
      if (task.isCompleted) return false;

      final subtasks = subtasksMap[task.id] ?? [];
      if (subtasks.isEmpty) return false;

      final completedCount = subtasks.where((s) => s.isCompleted).length;
      return completedCount > 0 && completedCount < subtasks.length;
    }).length;
  }

  /// Count completed tasks.
  /// 
  /// Completed tasks are those where isCompleted == true.
  static int countCompleted(List<Task> tasks) {
    return tasks.where((task) => task.isCompleted).length;
  }

  /// Count canceled/overdue tasks.
  /// 
  /// Canceled/overdue tasks are:
  /// - Not completed (isCompleted == false)
  /// - Have a due date in the past
  static int countCanceled(List<Task> tasks, {DateTime? now}) {
    final currentTime = now ?? DateTime.now();
    final today = DateTime(currentTime.year, currentTime.month, currentTime.day);

    return tasks.where((task) {
      if (task.isCompleted) return false;
      if (task.dueDate == null) return false;

      final dueDay = DateTime(
        task.dueDate!.year,
        task.dueDate!.month,
        task.dueDate!.day,
      );
      return dueDay.isBefore(today);
    }).length;
  }
}
