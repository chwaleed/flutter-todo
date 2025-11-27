import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subtask.dart';
import '../providers/task_provider.dart';
import '../repositories/task_repository.dart';

/// Widget for displaying and managing subtasks
class SubtaskListWidget extends StatefulWidget {
  final int taskId;
  final VoidCallback? onSubtaskChanged;

  const SubtaskListWidget({
    super.key,
    required this.taskId,
    this.onSubtaskChanged,
  });

  @override
  State<SubtaskListWidget> createState() => _SubtaskListWidgetState();
}

class _SubtaskListWidgetState extends State<SubtaskListWidget> {
  final _subtaskController = TextEditingController();
  List<Subtask> _subtasks = [];
  bool _isLoading = true;
  bool _isAddingSubtask = false;

  @override
  void initState() {
    super.initState();
    _loadSubtasks();
  }

  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  Future<void> _loadSubtasks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get repository from context
      final taskRepository = TaskRepositoryImpl();
      final subtasks = await taskRepository.getSubtasksByTaskId(widget.taskId);
      
      if (mounted) {
        setState(() {
          _subtasks = subtasks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load subtasks: $e')),
        );
      }
    }
  }

  Future<void> _addSubtask() async {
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
      _isAddingSubtask = true;
    });

    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.addSubtask(widget.taskId, title);
      
      _subtaskController.clear();
      await _loadSubtasks();

      // Notify parent to refresh
      if (widget.onSubtaskChanged != null) {
        widget.onSubtaskChanged!();
      }

      if (mounted && taskProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(taskProvider.error!)),
        );
        taskProvider.clearError();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAddingSubtask = false;
        });
      }
    }
  }

  Future<void> _toggleSubtask(Subtask subtask) async {
    try {
      final taskRepository = TaskRepositoryImpl();
      final updatedSubtask = subtask.copyWith(isCompleted: !subtask.isCompleted);
      await taskRepository.updateSubtask(updatedSubtask);
      
      await _loadSubtasks();
      
      // Reload tasks to update progress and notify parent
      if (mounted) {
        final taskProvider = Provider.of<TaskProvider>(context, listen: false);
        await taskProvider.loadTasks();
        
        // Notify parent to refresh
        if (widget.onSubtaskChanged != null) {
          widget.onSubtaskChanged!();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update subtask: $e')),
        );
      }
    }
  }

  Future<void> _deleteSubtask(Subtask subtask) async {
    if (!mounted) return;
    
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    try {
      final taskRepository = TaskRepositoryImpl();
      await taskRepository.deleteSubtask(subtask.id!);
      
      await _loadSubtasks();
      
      // Reload tasks to update progress
      await taskProvider.loadTasks();
      
      // Notify parent to refresh
      if (widget.onSubtaskChanged != null) {
        widget.onSubtaskChanged!();
      }
      
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Subtask deleted')),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Failed to delete subtask: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subtask list
        if (_subtasks.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _subtasks.length,
            itemBuilder: (context, index) {
              final subtask = _subtasks[index];
              return Dismissible(
                key: Key('subtask_${subtask.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Subtask'),
                          content: const Text(
                              'Are you sure you want to delete this subtask?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: TextButton.styleFrom(
                                  foregroundColor: Colors.red),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      ) ??
                      false;
                },
                onDismissed: (direction) {
                  _deleteSubtask(subtask);
                },
                child: CheckboxListTile(
                  value: subtask.isCompleted,
                  onChanged: (_) => _toggleSubtask(subtask),
                  title: Text(
                    subtask.title,
                    style: TextStyle(
                      decoration: subtask.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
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
                  decoration: const InputDecoration(
                    hintText: 'Add a subtask',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onSubmitted: (_) => _addSubtask(),
                  enabled: !_isAddingSubtask,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _isAddingSubtask ? null : _addSubtask,
                icon: _isAddingSubtask
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
