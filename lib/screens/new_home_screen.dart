import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../models/subtask.dart';
import '../models/task_creation_data.dart';
import '../providers/task_provider.dart';
import '../repositories/task_repository.dart';
import '../theme/app_theme.dart';
import '../utils/stats_calculator.dart';
import '../widgets/simplified_header_widget.dart';
import '../widgets/stats_dashboard.dart';
import '../widgets/task_card_new.dart';
import '../widgets/bottom_nav_bar_new.dart';
import '../widgets/enhanced_slide_up_panel.dart';
import '../widgets/empty_state_widget.dart';
import 'task_detail_screen.dart';
import 'settings_screen.dart';

/// Main home screen composing all new UI components.
/// 
/// Features:
/// - Personalized header with greeting
/// - Stats dashboard showing task statistics
/// - Scrollable task list with hidden scrollbar
/// - Bottom navigation with centered FAB
/// - Slide-up panel for task creation
/// 
/// Requirements: 1.1, 2.1, 3.1, 4.1
class NewHomeScreen extends StatefulWidget {
  const NewHomeScreen({super.key});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends State<NewHomeScreen>
    with TickerProviderStateMixin {
  /// Currently selected navigation index
  int _selectedIndex = 0;
  
  /// Whether the slide-up panel is open
  bool _isPanelOpen = false;
  
  /// Whether tasks are sorted by priority (Requirements 8.4)
  bool _sortByPriority = false;
  
  /// Repository for fetching subtasks
  final TaskRepository _taskRepository = TaskRepositoryImpl();
  
  /// Map of task ID to subtasks
  Map<int, List<Subtask>> _subtasksMap = {};
  
  /// Animation controller for task list entry animations
  late AnimationController _listAnimationController;
  
  /// Track newly added task IDs for animation (Requirement 8.5)
  Set<int> _newlyAddedTaskIds = {};

  @override
  void initState() {
    super.initState();
    _listAnimationController = AnimationController(
      duration: AppTheme.animationDuration,
      vsync: this,
    );
    
    // Load tasks and subtasks on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    super.dispose();
  }

  /// Load tasks and their subtasks
  Future<void> _loadData() async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.loadTasks();
    await _loadSubtasks(taskProvider.allTasks);
  }

  /// Load subtasks for all tasks
  Future<void> _loadSubtasks(List<Task> tasks) async {
    final Map<int, List<Subtask>> subtasksMap = {};
    
    for (final task in tasks) {
      if (task.id != null) {
        try {
          final subtasks = await _taskRepository.getSubtasksByTaskId(task.id!);
          subtasksMap[task.id!] = subtasks;
        } catch (e) {
          subtasksMap[task.id!] = [];
        }
      }
    }
    
    if (mounted) {
      setState(() {
        _subtasksMap = subtasksMap;
      });
    }
  }

  /// Calculate task statistics
  TaskStats _calculateStats(List<Task> tasks) {
    return StatsCalculator.calculate(tasks, _subtasksMap);
  }

  /// Toggle the slide-up panel
  void _togglePanel() {
    setState(() {
      _isPanelOpen = !_isPanelOpen;
    });
  }

  /// Handle navigation item tap
  void _onNavItemTapped(int index) {
    // Navigate to settings screen when profile icon (index 3) is tapped
    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const SettingsScreen(),
        ),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }
  
  /// Navigate to settings screen
  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  /// Handle task creation from enhanced slide-up panel
  Future<void> _onTaskSubmit(TaskCreationData taskData) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    // Store current task IDs before adding new task
    final currentTaskIds = taskProvider.allTasks
        .where((t) => t.id != null)
        .map((t) => t.id!)
        .toSet();
    
    // Convert TaskCreationData to Task
    final newTask = taskData.toTask();
    
    // Create the task
    final createdTask = await taskProvider.createTask(newTask);
    
    if (createdTask != null) {
      await _loadSubtasks(taskProvider.allTasks);
      
      // Find the newly added task ID
      final newTaskIds = taskProvider.allTasks
          .where((t) => t.id != null && !currentTaskIds.contains(t.id))
          .map((t) => t.id!)
          .toSet();
      
      // Close panel and mark new tasks for animation
      setState(() {
        _isPanelOpen = false;
        _newlyAddedTaskIds = newTaskIds;
      });
      
      // Clear the newly added flag after animation completes
      Future.delayed(AppTheme.animationDuration * 2, () {
        if (mounted) {
          setState(() {
            _newlyAddedTaskIds = {};
          });
        }
      });
    } else {
      // Show error message if task creation failed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              taskProvider.error ?? 'Failed to create task',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  /// Handle task completion toggle
  Future<void> _onToggleComplete(Task task) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    if (task.id != null) {
      if (task.isCompleted) {
        await taskProvider.uncompleteTask(task.id!);
      } else {
        await taskProvider.completeTask(task.id!);
      }
      await _loadSubtasks(taskProvider.allTasks);
    }
  }

  /// Navigate to task detail screen
  void _onTaskTap(Task task) {
    if (task.id == null) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(taskId: task.id!),
      ),
    ).then((_) {
      // Reload data when returning from detail screen
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          final tasks = taskProvider.allTasks;
          final stats = _calculateStats(tasks);
          
          // Filter tasks based on selected navigation index
          final displayTasks = _getDisplayTasks(tasks);
          
          return Stack(
            children: [
              // Main content
              Column(
                children: [
                  // Fixed header
                  SimplifiedHeaderWidget(
                    onSettingsTap: _navigateToSettings,
                  ),
                  
                  // Scrollable content
                  Expanded(
                    child: _buildScrollableContent(
                      taskProvider,
                      stats,
                      displayTasks,
                    ),
                  ),
                ],
              ),
              
              // Fixed bottom navigation
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: BottomNavBarNew(
                  selectedIndex: _selectedIndex,
                  onItemTapped: _onNavItemTapped,
                  onFabPressed: _togglePanel,
                  isFabOpen: _isPanelOpen,
                ),
              ),
              
              // Enhanced slide-up panel overlay
              EnhancedSlideUpPanel(
                isOpen: _isPanelOpen,
                onClose: _togglePanel,
                onSubmit: _onTaskSubmit,
              ),
            ],
          );
        },
      ),
    );
  }

  /// Get tasks to display based on selected navigation index
  List<Task> _getDisplayTasks(List<Task> allTasks) {
    List<Task> filteredTasks;
    
    switch (_selectedIndex) {
      case 0: // Home - show incomplete tasks
        filteredTasks = allTasks.where((t) => !t.isCompleted).toList();
        break;
      case 1: // Calendar - show tasks with due dates
        filteredTasks = allTasks.where((t) => t.dueDate != null).toList();
        break;
      case 2: // Documents - show all tasks
        filteredTasks = allTasks;
        break;
      case 3: // Profile - show completed tasks
        filteredTasks = allTasks.where((t) => t.isCompleted).toList();
        break;
      default:
        filteredTasks = allTasks;
    }
    
    // Apply priority sorting if enabled (Requirements 8.4)
    if (_sortByPriority) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      return taskProvider.sortTasksByPriority(filteredTasks);
    }
    
    return filteredTasks;
  }
  
  /// Toggle priority sorting
  void _togglePrioritySort() {
    setState(() {
      _sortByPriority = !_sortByPriority;
    });
  }

  /// Build the scrollable content area
  Widget _buildScrollableContent(
    TaskProvider taskProvider,
    TaskStats stats,
    List<Task> displayTasks,
  ) {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.accentColor,
      child: ScrollConfiguration(
        // Hide scrollbar for cleaner appearance (Requirement 8.2)
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: ListView(
          padding: EdgeInsets.only(
            bottom: AppTheme.bottomNavHeight + 
                   MediaQuery.of(context).padding.bottom + 
                   20,
          ),
          children: [
            // Stats dashboard (only show on Home tab)
            if (_selectedIndex == 0) ...[
              const SizedBox(height: 8),
              StatsDashboard(
                stats: stats,
                onOngoingTap: () => _filterByStatus('ongoing'),
                onInProcessTap: () => _filterByStatus('inProcess'),
                onCompletedTap: () => _filterByStatus('completed'),
                onCanceledTap: () => _filterByStatus('canceled'),
              ),
              const SizedBox(height: 24),
            ],
            
            // Section title with sort button (not shown for calendar view)
            if (_selectedIndex != 1) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.horizontalPadding,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _getSectionTitle(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Row(
                      children: [
                        // Priority sort button (Requirements 8.4)
                        InkWell(
                          onTap: _togglePrioritySort,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _sortByPriority
                                  ? AppTheme.accentColor.withValues(alpha: 0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.sort,
                                  size: 16,
                                  color: _sortByPriority
                                      ? AppTheme.accentColor
                                      : AppTheme.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Priority',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _sortByPriority
                                        ? AppTheme.accentColor
                                        : AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${displayTasks.length} tasks',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Task list or empty state
            if (taskProvider.isLoading)
              _buildLoadingState()
            else if (displayTasks.isEmpty)
              _buildEmptyState()
            else if (_selectedIndex == 1)
              // Calendar view with date organization (Requirement 7.6)
              _buildCalendarView(displayTasks)
            else
              _buildTaskList(displayTasks),
          ],
        ),
      ),
    );
  }

  /// Get section title based on selected navigation index
  String _getSectionTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'My Tasks';
      case 1:
        return 'Scheduled';
      case 2:
        return 'All Tasks';
      case 3:
        return 'Completed';
      default:
        return 'Tasks';
    }
  }

  /// Filter tasks by status (for stats card taps)
  void _filterByStatus(String status) {
    // For now, just switch to the appropriate tab
    switch (status) {
      case 'ongoing':
      case 'inProcess':
        setState(() => _selectedIndex = 0);
        break;
      case 'completed':
        setState(() => _selectedIndex = 3);
        break;
      case 'canceled':
        setState(() => _selectedIndex = 0);
        break;
    }
  }

  /// Build loading state
  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.all(48),
      child: Center(
        child: CircularProgressIndicator(
          color: AppTheme.accentColor,
        ),
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.horizontalPadding,
        vertical: 48,
      ),
      child: EmptyStateWidget(
        icon: Icons.task_alt_outlined,
        title: _getEmptyStateTitle(),
        message: _getEmptyStateSubtitle(),
      ),
    );
  }

  /// Get empty state title based on selected tab
  String _getEmptyStateTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'No tasks yet';
      case 1:
        return 'No scheduled tasks';
      case 2:
        return 'No tasks';
      case 3:
        return 'No completed tasks';
      default:
        return 'No tasks';
    }
  }

  /// Get empty state subtitle based on selected tab
  String _getEmptyStateSubtitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Tap the + button to create your first task';
      case 1:
        return 'Tasks with due dates will appear here';
      case 2:
        return 'All your tasks will appear here';
      case 3:
        return 'Completed tasks will appear here';
      default:
        return 'Create a task to get started';
    }
  }

  /// Build calendar view with tasks organized by date (Requirement 7.6)
  Widget _buildCalendarView(List<Task> tasks) {
    // Group tasks by due date
    final Map<DateTime, List<Task>> tasksByDate = {};
    
    for (final task in tasks) {
      if (task.dueDate != null) {
        // Normalize to date only (remove time component)
        final dateKey = DateTime(
          task.dueDate!.year,
          task.dueDate!.month,
          task.dueDate!.day,
        );
        
        if (!tasksByDate.containsKey(dateKey)) {
          tasksByDate[dateKey] = [];
        }
        tasksByDate[dateKey]!.add(task);
      }
    }
    
    // Sort dates
    final sortedDates = tasksByDate.keys.toList()..sort();
    
    // Build grouped view
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.horizontalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: sortedDates.map((date) {
          final tasksForDate = tasksByDate[date]!;
          return _buildDateGroup(date, tasksForDate);
        }).toList(),
      ),
    );
  }
  
  /// Build a date group with its tasks
  Widget _buildDateGroup(DateTime date, List<Task> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    
    // Determine date label
    String dateLabel;
    Color dateColor;
    
    if (date.isAtSameMomentAs(today)) {
      dateLabel = 'Today';
      dateColor = AppTheme.accentColor;
    } else if (date.isAtSameMomentAs(tomorrow)) {
      dateLabel = 'Tomorrow';
      dateColor = AppTheme.accentColor;
    } else if (date.isBefore(today)) {
      dateLabel = _formatDate(date);
      dateColor = const Color(0xFFEF4444); // Red for overdue
    } else {
      dateLabel = _formatDate(date);
      dateColor = AppTheme.textPrimary;
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date header
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: dateColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                dateLabel,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: dateColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
        
        // Tasks for this date
        ...tasks.asMap().entries.map((entry) {
          final index = entry.key;
          final task = entry.value;
          final subtasks = _subtasksMap[task.id] ?? [];
          final isNewlyAdded = task.id != null && 
                               _newlyAddedTaskIds.contains(task.id);
          
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < tasks.length - 1 ? AppTheme.cardGap : 16,
            ),
            child: _buildAnimatedTaskCard(task, subtasks, index, isNewlyAdded),
          );
        }).toList(),
      ],
    );
  }
  
  /// Format date for display
  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  /// Build the task list with animations
  Widget _buildTaskList(List<Task> tasks) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.horizontalPadding,
      ),
      child: Column(
        children: List.generate(tasks.length, (index) {
          final task = tasks[index];
          final subtasks = _subtasksMap[task.id] ?? [];
          final isNewlyAdded = task.id != null && 
                               _newlyAddedTaskIds.contains(task.id);
          
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < tasks.length - 1 ? AppTheme.cardGap : 0,
            ),
            child: _buildAnimatedTaskCard(task, subtasks, index, isNewlyAdded),
          );
        }),
      ),
    );
  }

  /// Build an animated task card with slide-up animation
  /// 
  /// [isNewlyAdded] triggers a more prominent animation for newly created tasks
  /// (Requirement 8.5)
  Widget _buildAnimatedTaskCard(
    Task task, 
    List<Subtask> subtasks, 
    int index,
    bool isNewlyAdded,
  ) {
    // Use unique key based on task ID to ensure proper animation
    final key = ValueKey(task.id ?? index);
    
    // Stagger the animation based on index for initial load
    final delay = index * 0.1;
    
    // Newly added tasks get a more prominent slide-up animation
    if (isNewlyAdded) {
      return _NewTaskEntryAnimation(
        key: key,
        child: TaskCardNew(
          task: task,
          subtasks: subtasks,
          onTap: () => _onTaskTap(task),
          onToggleComplete: () => _onToggleComplete(task),
        ),
      );
    }
    
    // Regular staggered animation for initial load
    return TweenAnimationBuilder<double>(
      key: key,
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(
        milliseconds: AppTheme.animationDuration.inMilliseconds + 
                     (delay * 1000).toInt(),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: TaskCardNew(
        task: task,
        subtasks: subtasks,
        onTap: () => _onTaskTap(task),
        onToggleComplete: () => _onToggleComplete(task),
      ),
    );
  }
}

/// Animation widget for newly added task entries (Requirement 8.5)
/// 
/// Provides a more prominent slide-up animation with scale effect
/// when a new task is created via the slide-up panel.
class _NewTaskEntryAnimation extends StatefulWidget {
  final Widget child;
  
  const _NewTaskEntryAnimation({
    super.key,
    required this.child,
  });
  
  @override
  State<_NewTaskEntryAnimation> createState() => _NewTaskEntryAnimationState();
}

class _NewTaskEntryAnimationState extends State<_NewTaskEntryAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    // Slide up from 40px below
    _slideAnimation = Tween<double>(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
    
    // Fade in
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    
    // Scale from 0.95 to 1.0 for a subtle pop effect
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    
    // Start animation immediately
    _controller.forward();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
