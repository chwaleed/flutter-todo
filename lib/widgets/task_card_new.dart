import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/subtask.dart';
import '../theme/app_theme.dart';
import '../utils/progress_calculator.dart';
import 'circular_progress_widget.dart';

/// Modern task card widget with circular progress indicator.
///
/// Features:
/// - Completion circle button for toggling task status
/// - Task title with proper truncation
/// - Category tag derived from task properties
/// - Subtask count indicator
/// - Circular progress indicator showing completion percentage
/// - Completed state styling (reduced opacity, strikethrough)
/// - Hover/press effects with elevated shadow
class TaskCardNew extends StatefulWidget {
  /// The task to display
  final Task task;

  /// List of subtasks for this task
  final List<Subtask> subtasks;

  /// Callback when the card is tapped
  final VoidCallback? onTap;

  /// Callback when the completion circle is tapped
  final VoidCallback? onToggleComplete;

  const TaskCardNew({
    super.key,
    required this.task,
    this.subtasks = const [],
    this.onTap,
    this.onToggleComplete,
  });

  @override
  State<TaskCardNew> createState() => _TaskCardNewState();
}

class _TaskCardNewState extends State<TaskCardNew>
    with TickerProviderStateMixin {
  bool _isPressed = false;
  bool _isHovered = false;
  
  late AnimationController _completionAnimationController;
  late Animation<double> _completionScaleAnimation;
  
  late AnimationController _pressAnimationController;
  late Animation<double> _pressScaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Completion circle animation
    _completionAnimationController = AnimationController(
      duration: AppTheme.fastAnimationDuration,
      vsync: this,
    );
    _completionScaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(
        parent: _completionAnimationController,
        curve: Curves.easeInOut,
      ),
    );
    
    // Card press scale animation (Requirements 9.4, 9.5)
    _pressAnimationController = AnimationController(
      duration: AppTheme.fastAnimationDuration,
      vsync: this,
    );
    _pressScaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(
        parent: _pressAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _completionAnimationController.dispose();
    _pressAnimationController.dispose();
    super.dispose();
  }
  
  /// Handle press down - scale down the card
  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _pressAnimationController.forward();
  }
  
  /// Handle press up - return to normal size
  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _pressAnimationController.reverse();
  }
  
  /// Handle tap cancel - return to normal size
  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _pressAnimationController.reverse();
  }
  
  /// Handle hover enter (for desktop/web) - show elevated shadow
  void _handleHoverEnter(PointerEvent event) {
    setState(() => _isHovered = true);
  }
  
  /// Handle hover exit - return to normal shadow
  void _handleHoverExit(PointerEvent event) {
    setState(() => _isHovered = false);
  }


  /// Get the category tag text derived from task properties.
  /// 
  /// Derives category from:
  /// - Task description keywords
  /// - Due date presence
  /// - Repeat settings
  String getCategoryTag() {
    // Check for repeat settings first
    if (widget.task.repeatSettings != null) {
      return 'Recurring';
    }

    // Check description for keywords
    final description = widget.task.description?.toLowerCase() ?? '';
    if (description.contains('design')) return 'Design';
    if (description.contains('develop') || description.contains('code')) {
      return 'Development';
    }
    if (description.contains('meet') || description.contains('call')) {
      return 'Meeting';
    }
    if (description.contains('personal') || description.contains('home')) {
      return 'Personal';
    }

    // Check title for keywords
    final title = widget.task.title.toLowerCase();
    if (title.contains('design')) return 'Design';
    if (title.contains('develop') || title.contains('code') || title.contains('fix')) {
      return 'Development';
    }
    if (title.contains('meet') || title.contains('call')) return 'Meeting';
    if (title.contains('personal') || title.contains('home')) return 'Personal';

    // Default category
    return 'Task';
  }

  /// Get the progress percentage for this task.
  double getProgressPercentage() {
    return ProgressCalculator.calculatePercentage(widget.task, widget.subtasks);
  }

  /// Get the color for the category tag.
  Color _getCategoryColor() {
    final category = getCategoryTag();
    switch (category) {
      case 'Design':
        return AppTheme.progressMedium;
      case 'Development':
        return AppTheme.ongoingBlue;
      case 'Meeting':
        return AppTheme.inProcessYellow;
      case 'Personal':
        return AppTheme.completedTeal;
      case 'Recurring':
        return AppTheme.accentColor;
      default:
        return AppTheme.textMuted;
    }
  }

  /// Get the color for priority indicator.
  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppTheme.canceledRed;
      case TaskPriority.medium:
        return AppTheme.accentColor;
      case TaskPriority.low:
        return AppTheme.ongoingBlue;
    }
  }

  /// Get the icon for priority indicator.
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

  /// Check if task should have distinct visual treatment.
  /// High-priority incomplete tasks get special styling.
  bool _shouldHighlightTask() {
    return widget.task.priority == TaskPriority.high && !widget.task.isCompleted;
  }

  void _handleToggleComplete() {
    _completionAnimationController.forward().then((_) {
      widget.onToggleComplete?.call();
      _completionAnimationController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.task.isCompleted;
    final progressPercentage = getProgressPercentage();
    final subtaskCount = widget.subtasks.length;
    final completedSubtaskCount =
        widget.subtasks.where((s) => s.isCompleted).length;
    final shouldHighlight = _shouldHighlightTask();

    // Determine shadow based on hover/press state (Requirement 9.1)
    final showElevatedShadow = _isHovered || _isPressed;

    return MouseRegion(
      // Handle hover for desktop/web (Requirement 9.1)
      onEnter: _handleHoverEnter,
      onExit: _handleHoverExit,
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onTap,
        child: ScaleTransition(
          // Scale animation on press (Requirements 9.4, 9.5)
          scale: _pressScaleAnimation,
          child: AnimatedContainer(
            duration: AppTheme.fastAnimationDuration,
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              // High-priority incomplete tasks get red border (Requirements 8.3, 8.5)
              border: shouldHighlight
                  ? Border.all(
                      color: AppTheme.canceledRed,
                      width: 2,
                    )
                  : null,
              boxShadow: showElevatedShadow 
                  ? AppTheme.elevatedCardShadow 
                  : AppTheme.cardShadow,
            ),
            child: AnimatedOpacity(
              duration: AppTheme.animationDuration,
              opacity: isCompleted ? 0.6 : 1.0,
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                child: Row(
                  children: [
                    // Completion circle button
                    _buildCompletionCircle(isCompleted),
                    const SizedBox(width: 12),
                    // Task content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Task title
                          _buildTitle(isCompleted),
                          const SizedBox(height: 8),
                          // Category tag, priority indicator, and subtask count
                          Row(
                            children: [
                              _buildCategoryTag(),
                              const SizedBox(width: 8),
                              // Priority indicator (Requirements 8.3)
                              _buildPriorityIndicator(),
                              if (subtaskCount > 0) ...[
                                const SizedBox(width: 8),
                                _buildSubtaskCount(
                                  completedSubtaskCount,
                                  subtaskCount,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Circular progress indicator
                    CircularProgressWidget(
                      percentage: progressPercentage,
                      size: AppTheme.progressSize,
                      strokeWidth: AppTheme.progressStrokeWidth,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }


  /// Build the completion circle button.
  Widget _buildCompletionCircle(bool isCompleted) {
    return ScaleTransition(
      scale: _completionScaleAnimation,
      child: GestureDetector(
        onTap: _handleToggleComplete,
        child: AnimatedContainer(
          duration: AppTheme.animationDuration,
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? AppTheme.completedTeal : Colors.transparent,
            border: Border.all(
              color: isCompleted ? AppTheme.completedTeal : AppTheme.textMuted,
              width: 2,
            ),
          ),
          child: isCompleted
              ? const Icon(
                  Icons.check,
                  size: 14,
                  color: Colors.white,
                )
              : null,
        ),
      ),
    );
  }

  /// Build the task title with truncation and completed styling.
  Widget _buildTitle(bool isCompleted) {
    return Text(
      widget.task.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: isCompleted ? AppTheme.textMuted : AppTheme.textPrimary,
        decoration: isCompleted ? TextDecoration.lineThrough : null,
        decorationColor: AppTheme.textMuted,
      ),
    );
  }

  /// Build the category tag.
  Widget _buildCategoryTag() {
    final category = getCategoryTag();
    final color = _getCategoryColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.tagRadius),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  /// Build the priority indicator.
  /// Shows visual indicator for task priority (Requirements 8.3)
  Widget _buildPriorityIndicator() {
    final priority = widget.task.priority;
    final color = _getPriorityColor(priority);
    final icon = _getPriorityIcon(priority);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.tagRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            priority.name.toUpperCase(),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Build the subtask count indicator.
  Widget _buildSubtaskCount(int completed, int total) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.checklist_rounded,
          size: 14,
          color: AppTheme.textMuted,
        ),
        const SizedBox(width: 4),
        Text(
          '$completed/$total',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
