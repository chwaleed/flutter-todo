import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/subtask.dart';
import '../models/repeat_settings.dart';
import '../providers/task_provider.dart';
import '../repositories/task_repository.dart';
import '../widgets/subtask_manager_widget.dart';
import '../widgets/date_time_picker_widget.dart';
import '../widgets/priority_selector_widget.dart';
import '../widgets/progress_bar_widget.dart';

/// Screen displaying full task details with inline editing capabilities
class TaskDetailScreen extends StatefulWidget {
  final int taskId;

  const TaskDetailScreen({
    super.key,
    required this.taskId,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  Task? _task;
  List<Subtask> _subtasks = [];
  double _progress = 0.0;
  int _completedSubtasks = 0;
  int _totalSubtasks = 0;
  bool _isLoading = true;
  bool _isEditing = false;
  
  // Edit mode controllers and state
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  DateTime? _selectedDueDate;
  TimeOfDay? _selectedDueTime;
  TaskPriority _selectedPriority = TaskPriority.medium;
  
  // Original values for cancellation
  Task? _originalTask;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _loadTask();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadTask() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final task = taskProvider.getTaskById(widget.taskId);
      
      if (task != null) {
        final progress = await taskProvider.getTaskProgress(widget.taskId);
        
        // Get subtasks
        final taskRepository = TaskRepositoryImpl();
        final subtasks = await taskRepository.getSubtasksByTaskId(widget.taskId);
        final completed = subtasks.where((s) => s.isCompleted).length;
        
        if (mounted) {
          setState(() {
            _task = task;
            _subtasks = subtasks;
            _progress = progress;
            _completedSubtasks = completed;
            _totalSubtasks = subtasks.length;
            _isLoading = false;
            
            // Initialize edit controllers with current values
            _titleController.text = task.title;
            _descriptionController.text = task.description ?? '';
            _selectedDueDate = task.dueDate;
            _selectedDueTime = task.dueTime != null 
                ? TimeOfDay.fromDateTime(task.dueTime!)
                : null;
            _selectedPriority = task.priority;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task not found')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load task: $e')),
        );
      }
    }
  }

  /// Toggle edit mode
  void _toggleEditMode() {
    if (_task == null) return;
    
    setState(() {
      _isEditing = !_isEditing;
      
      if (_isEditing) {
        // Store original task for cancellation
        _originalTask = _task;
      } else {
        // Reset to original values if canceling
        _cancelEditing();
      }
    });
  }

  /// Save changes made in edit mode
  Future<void> _saveChanges() async {
    if (_task == null) return;

    // Validate title
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task title cannot be empty'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Convert TimeOfDay to DateTime if both date and time are selected
    DateTime? dueTime;
    if (_selectedDueDate != null && _selectedDueTime != null) {
      dueTime = DateTime(
        _selectedDueDate!.year,
        _selectedDueDate!.month,
        _selectedDueDate!.day,
        _selectedDueTime!.hour,
        _selectedDueTime!.minute,
      );
    }

    // Create updated task
    final updatedTask = _task!.copyWith(
      title: title,
      description: _descriptionController.text.trim().isEmpty 
          ? null 
          : _descriptionController.text.trim(),
      dueDate: _selectedDueDate,
      dueTime: dueTime,
      priority: _selectedPriority,
      updatedAt: DateTime.now(),
    );

    // Update task via provider
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final result = await taskProvider.updateTask(updatedTask);

    if (mounted) {
      if (result != null) {
        setState(() {
          _isEditing = false;
          _originalTask = null;
        });
        
        // Reload task to get updated data
        await _loadTask();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (taskProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(taskProvider.error!),
            backgroundColor: Colors.red,
          ),
        );
        taskProvider.clearError();
      }
    }
  }

  /// Cancel editing and restore original values
  void _cancelEditing() {
    if (_originalTask != null) {
      setState(() {
        _titleController.text = _originalTask!.title;
        _descriptionController.text = _originalTask!.description ?? '';
        _selectedDueDate = _originalTask!.dueDate;
        _selectedDueTime = _originalTask!.dueTime != null
            ? TimeOfDay.fromDateTime(_originalTask!.dueTime!)
            : null;
        _selectedPriority = _originalTask!.priority;
        _isEditing = false;
        _originalTask = null;
      });
    }
  }

  /// Handle adding a subtask
  Future<void> _handleAddSubtask(String title) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final subtask = await taskProvider.addSubtask(widget.taskId, title);

    if (mounted) {
      if (subtask != null) {
        // Reload task to update subtasks and progress
        await _loadTask();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subtask added'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      } else if (taskProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(taskProvider.error!),
            backgroundColor: Colors.red,
          ),
        );
        taskProvider.clearError();
      }
    }
  }

  /// Handle toggling subtask completion
  Future<void> _handleToggleSubtask(Subtask subtask) async {
    if (subtask.id == null) return;

    final taskRepository = TaskRepositoryImpl();
    
    try {
      // Toggle the subtask completion
      final updatedSubtask = subtask.copyWith(
        isCompleted: !subtask.isCompleted,
      );
      await taskRepository.updateSubtask(updatedSubtask);

      // Reload task to update progress
      await _loadTask();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update subtask: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Handle deleting a subtask
  Future<void> _handleDeleteSubtask(Subtask subtask) async {
    if (subtask.id == null) return;

    final taskRepository = TaskRepositoryImpl();
    
    try {
      await taskRepository.deleteSubtask(subtask.id!);

      // Reload task to update subtasks and progress
      await _loadTask();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subtask deleted'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete subtask: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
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
    );

    if (confirmed == true && mounted) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final success = await taskProvider.deleteTask(widget.taskId);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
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
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Task Details'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_task == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Task Details'),
        ),
        body: const Center(
          child: Text('Task not found'),
        ),
      );
    }

    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'Task Details'),
        actions: [
          if (!_isEditing) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEditMode,
              tooltip: 'Edit task',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteTask,
              tooltip: 'Delete task',
            ),
          ],
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTask,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Task title (editable in edit mode)
            if (_isEditing)
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                maxLength: 200,
                style: Theme.of(context).textTheme.titleLarge,
              )
            else
              Text(
                _task!.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      decoration: _task!.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
              ),
            const SizedBox(height: 16),

            // Completion status chip (view mode only)
            if (!_isEditing)
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  label: Text(_task!.isCompleted ? 'Completed' : 'Pending'),
                  backgroundColor: _task!.isCompleted
                      ? Colors.green.shade100
                      : Colors.blue.shade100,
                  labelStyle: TextStyle(
                    color: _task!.isCompleted
                        ? Colors.green.shade900
                        : Colors.blue.shade900,
                  ),
                ),
              ),
            if (!_isEditing) const SizedBox(height: 16),

            // Description (editable in edit mode)
            if (_isEditing)
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
                minLines: 3,
              )
            else if (_task!.description != null &&
                _task!.description!.isNotEmpty) ...[
              Text(
                'Description',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _task!.description!,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
            const SizedBox(height: 16),

            // Priority (editable in edit mode)
            if (_isEditing) ...[
              PrioritySelectorWidget(
                selectedPriority: _selectedPriority,
                onChanged: (priority) {
                  setState(() {
                    _selectedPriority = priority;
                  });
                },
              ),
              const SizedBox(height: 16),
            ] else ...[
              Text(
                'Priority',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    _getPriorityIcon(_task!.priority),
                    color: _getPriorityColor(_task!.priority),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getPriorityLabel(_task!.priority),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: _getPriorityColor(_task!.priority),
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Due date and time (editable in edit mode)
            if (_isEditing) ...[
              Text(
                'Due Date & Time',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              DateTimePickerWidget(
                selectedDate: _selectedDueDate,
                selectedTime: _selectedDueTime,
                onDateChanged: (date) {
                  setState(() {
                    _selectedDueDate = date;
                    if (date == null) {
                      _selectedDueTime = null;
                    }
                  });
                },
                onTimeChanged: (time) {
                  setState(() {
                    _selectedDueTime = time;
                  });
                },
              ),
              const SizedBox(height: 16),
            ] else if (_task!.dueDate != null) ...[
              Text(
                'Due Date',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    dateFormat.format(_task!.dueDate!),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (_task!.dueTime != null) ...[
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      timeFormat.format(_task!.dueTime!),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Recurring task information (view mode only)
            if (!_isEditing &&
                _task!.repeatSettings != null &&
                _task!.repeatSettings!.type != RepeatType.none) ...[
              Text(
                'Repeat Settings',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.repeat, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            _getRepeatTypeLabel(_task!.repeatSettings!.type),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                      if (_task!.repeatSettings!.type == RepeatType.weekly &&
                          _task!.repeatSettings!.daysOfWeek != null &&
                          _task!.repeatSettings!.daysOfWeek!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Days: ${_formatDaysOfWeek(_task!.repeatSettings!.daysOfWeek!)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Save and Cancel buttons (edit mode only)
            if (_isEditing) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cancelEditing,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveChanges,
                      icon: const Icon(Icons.check),
                      label: const Text('Save'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Progress bar (if there are subtasks, view mode only)
            if (!_isEditing && _totalSubtasks > 0) ...[
              ProgressBarWidget(
                progress: _progress,
                completedCount: _completedSubtasks,
                totalCount: _totalSubtasks,
              ),
              const SizedBox(height: 16),
            ],

            // Subtasks section (view mode only)
            if (!_isEditing) ...[
              SubtaskManagerWidget(
                taskId: widget.taskId,
                subtasks: _subtasks,
                onAdd: _handleAddSubtask,
                onToggle: _handleToggleSubtask,
                onDelete: _handleDeleteSubtask,
              ),
              const SizedBox(height: 16),
            ],

            // Timestamps (view mode only)
            if (!_isEditing) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Created: ${dateFormat.format(_task!.createdAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Updated: ${dateFormat.format(_task!.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getRepeatTypeLabel(RepeatType type) {
    switch (type) {
      case RepeatType.daily:
        return 'Daily';
      case RepeatType.weekly:
        return 'Weekly';
      case RepeatType.none:
        return 'None';
    }
  }

  String _formatDaysOfWeek(List<int> days) {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days.map((d) => dayNames[d - 1]).join(', ');
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return const Color(0xFFEF4444); // Red
      case TaskPriority.medium:
        return const Color(0xFFF59E0B); // Orange
      case TaskPriority.low:
        return const Color(0xFF3B82F6); // Blue
    }
  }

  IconData _getPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Icons.priority_high;
      case TaskPriority.medium:
        return Icons.remove;
      case TaskPriority.low:
        return Icons.arrow_downward;
    }
  }

  String _getPriorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }
}
