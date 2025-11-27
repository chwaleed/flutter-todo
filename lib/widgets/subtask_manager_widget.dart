import 'package:flutter/material.dart';
import '../models/subtask.dart';
import '../utils/progress_calculator.dart';

/// Widget for managing subtasks within a task detail screen
/// 
/// Features:
/// - Display list of subtasks with checkboxes
/// - Add new subtasks with inline input
/// - Toggle subtask completion
/// - Delete subtasks with swipe gesture
/// - Show subtask count and completion percentage
class SubtaskManagerWidget extends StatefulWidget {
  final int taskId;
  final List<Subtask> subtasks;
  final Function(String title) onAdd;
  final Function(Subtask subtask) onToggle;
  final Function(Subtask subtask) onDelete;

  const SubtaskManagerWidget({
    super.key,
    required this.taskId,
    required this.subtasks,
    required this.onAdd,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<SubtaskManagerWidget> createState() => _SubtaskManagerWidgetState();
}

class _SubtaskManagerWidgetState extends State<SubtaskManagerWidget> {
  final TextEditingController _subtaskController = TextEditingController();
  bool _isAdding = false;

  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  /// Calculate completion percentage
  double get _completionPercentage {
    if (widget.subtasks.isEmpty) return 0.0;
    final completedCount = widget.subtasks.where((s) => s.isCompleted).length;
    return (completedCount / widget.subtasks.length) * 100.0;
  }

  /// Get completed subtask count
  int get _completedCount {
    return widget.subtasks.where((s) => s.isCompleted).length;
  }

  /// Handle adding a new subtask
  Future<void> _handleAddSubtask() async {
    final title = _subtaskController.text.trim();
    
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Subtask title cannot be empty'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isAdding = true;
    });

    try {
      await widget.onAdd(title);
      _subtaskController.clear();
    } finally {
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
      }
    }
  }

  /// Handle toggling subtask completion
  Future<void> _handleToggleSubtask(Subtask subtask) async {
    await widget.onToggle(subtask);
  }

  /// Handle deleting a subtask
  Future<void> _handleDeleteSubtask(Subtask subtask) async {
    await widget.onDelete(subtask);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressColor = ProgressCalculator.getProgressColor(_completionPercentage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with count and percentage
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtasks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.subtasks.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: progressColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: progressColor.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_completedCount/${widget.subtasks.length}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: progressColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_completionPercentage.toStringAsFixed(0)}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: progressColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Subtask list
        if (widget.subtasks.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.subtasks.length,
            itemBuilder: (context, index) {
              final subtask = widget.subtasks[index];
              return Dismissible(
                key: Key('subtask_${subtask.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Subtask'),
                      content: const Text(
                        'Are you sure you want to delete this subtask?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ) ?? false;
                },
                onDismissed: (direction) {
                  _handleDeleteSubtask(subtask);
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: CheckboxListTile(
                    value: subtask.isCompleted,
                    onChanged: (_) => _handleToggleSubtask(subtask),
                    title: Text(
                      subtask.title,
                      style: TextStyle(
                        decoration: subtask.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: subtask.isCompleted
                            ? theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.5)
                            : null,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                  ),
                ),
              );
            },
          ),

        // Add subtask input
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _subtaskController,
                  decoration: InputDecoration(
                    hintText: 'Add a subtask',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    prefixIcon: const Icon(Icons.add_task, size: 20),
                  ),
                  onSubmitted: (_) => _handleAddSubtask(),
                  enabled: !_isAdding,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _isAdding ? null : _handleAddSubtask,
                icon: _isAdding
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add),
                tooltip: 'Add subtask',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
