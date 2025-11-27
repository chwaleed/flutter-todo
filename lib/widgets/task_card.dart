import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/repeat_settings.dart';

/// Card widget displaying a single task with title, description, and due date
class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onComplete,
    this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.7).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleComplete() {
    _animationController.forward().then((_) {
      if (widget.onComplete != null) {
        widget.onComplete!();
      }
      _animationController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: Dismissible(
        key: Key('task_${widget.task.id}'),
        background: _buildSwipeBackground(
          context,
          alignment: Alignment.centerLeft,
          color: Colors.green,
          icon: Icons.check,
          label: 'Complete',
        ),
        secondaryBackground: _buildSwipeBackground(
          context,
          alignment: Alignment.centerRight,
          color: Colors.red,
          icon: Icons.delete,
          label: 'Delete',
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            // Swipe right - complete
            _handleComplete();
            return false; // Don't dismiss, let the callback handle it
          } else {
            // Swipe left - delete
            return await _showDeleteConfirmation(context);
          }
        },
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart && widget.onDelete != null) {
            widget.onDelete!();
          }
        },
        child: Card(
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Completion checkbox
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Checkbox(
                          value: widget.task.isCompleted,
                          onChanged: (_) => _handleComplete(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Task content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Task title
                            Text(
                              widget.task.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    decoration: widget.task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: widget.task.isCompleted
                                        ? Theme.of(context).textTheme.bodyMedium?.color
                                        : null,
                                  ),
                            ),
                            // Description
                            if (widget.task.description != null && widget.task.description!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                widget.task.description!,
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            // Due date and time
                            if (widget.task.dueDate != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getDueDateColor(context).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.calendar_today_rounded,
                                      size: 14,
                                      color: _getDueDateColor(context),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      dateFormat.format(widget.task.dueDate!),
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: _getDueDateColor(context),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    if (widget.task.dueTime != null) ...[
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.access_time_rounded,
                                        size: 14,
                                        color: _getDueDateColor(context),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        timeFormat.format(widget.task.dueTime!),
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: _getDueDateColor(context),
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Repeat indicator
                      if (widget.task.repeatSettings != null &&
                          widget.task.repeatSettings!.type != RepeatType.none)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.repeat_rounded,
                            size: 18,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground(
    BuildContext context, {
    required Alignment alignment,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      alignment: alignment,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getDueDateColor(BuildContext context) {
    if (widget.task.isCompleted) {
      return Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
    }

    if (widget.task.dueDate == null) {
      return Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(
      widget.task.dueDate!.year,
      widget.task.dueDate!.month,
      widget.task.dueDate!.day,
    );

    if (dueDate.isBefore(today)) {
      return Colors.red;
    } else if (dueDate.isAtSameMomentAs(today)) {
      return Colors.orange;
    } else {
      return Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;
    }
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Task'),
            content: const Text('Are you sure you want to delete this task?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
