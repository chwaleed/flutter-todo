# Design Document: UI Redesign

## Overview

This design document outlines the comprehensive UI redesign of the Flutter task management application. The redesign transforms the existing Material Design interface into a modern, mobile-first design featuring a personalized header, statistics dashboard, circular progress indicators, bottom navigation with floating action button, and slide-up task creation panel.

The redesign maintains all existing functionality while completely overhauling the visual presentation to match the provided Design.html mockup.

## Architecture

The redesign follows the existing architecture pattern with modifications to the presentation layer:

```mermaid
graph TB
    subgraph Presentation Layer
        NewHomeScreen[New Home Screen]
        HeaderWidget[Header Widget]
        StatsDashboard[Stats Dashboard]
        TaskCardNew[New Task Card]
        CircularProgress[Circular Progress Widget]
        BottomNavBar[Bottom Navigation Bar]
        SlideUpPanel[Slide-Up Panel]
    end

    subgraph State Management
        TaskProvider[Task Provider]
        ThemeProvider[Theme Provider]
    end

    subgraph Business Logic
        TaskService[Task Service]
        StatsCalculator[Stats Calculator]
    end

    subgraph Data Layer
        TaskRepository[Task Repository]
        SQLiteDB[(SQLite Database)]
    end

    NewHomeScreen --> HeaderWidget
    NewHomeScreen --> StatsDashboard
    NewHomeScreen --> TaskCardNew
    NewHomeScreen --> BottomNavBar
    NewHomeScreen --> SlideUpPanel
    TaskCardNew --> CircularProgress

    NewHomeScreen --> TaskProvider
    NewHomeScreen --> ThemeProvider
    StatsDashboard --> StatsCalculator
    TaskProvider --> TaskService
    TaskService --> TaskRepository
    TaskRepository --> SQLiteDB
```

## Components and Interfaces

### 1. AppTheme (lib/theme/app_theme.dart)

Centralized theme configuration for the new design.

```dart
class AppTheme {
  // Colors
  static const Color backgroundColor = Color(0xFFFAFAFA);
  static const Color accentColor = Color(0xFFFF7F57);
  static const Color cardBackground = Colors.white;

  // Stats card colors
  static const Color ongoingBlue = Color(0xFF3B82F6);
  static const Color inProcessYellow = Color(0xFFFBBF24);
  static const Color completedTeal = Color(0xFF4FD2C2);
  static const Color canceledRed = Color(0xFFFF6B6B);

  // Progress colors
  static const Color progressLow = Color(0xFFFDC453);    // 0-50%
  static const Color progressMedium = Color(0xFF5E92F3); // 51-99%
  static const Color progressHigh = Color(0xFF4FD2C2);   // 100%

  // Typography
  static const String fontFamily = 'PlusJakartaSans';

  // Border radius
  static const double cardRadius = 20.0;
  static const double statsCardRadius = 24.0;

  static ThemeData get lightTheme => ThemeData(...);
}
```

### 2. HeaderWidget (lib/widgets/header_widget.dart)

Displays personalized greeting with avatar and menu button.

```dart
class HeaderWidget extends StatelessWidget {
  String getGreeting() // Returns Morning/Afternoon/Evening based on time
  Widget build(BuildContext context)
}
```

### 3. StatsDashboard (lib/widgets/stats_dashboard.dart)

Grid of four colored cards showing task statistics.

```dart
class StatsDashboard extends StatelessWidget {
  final int ongoingCount;
  final int inProcessCount;
  final int completedCount;
  final int canceledCount;

  Widget build(BuildContext context)
}

class StatsCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  Widget build(BuildContext context)
}
```

### 4. TaskCardNew (lib/widgets/task_card_new.dart)

Modern task card with circular progress indicator.

```dart
class TaskCardNew extends StatelessWidget {
  final Task task;
  final int subtaskCount;
  final int completedSubtaskCount;
  final VoidCallback? onTap;
  final VoidCallback? onToggleComplete;

  String getCategoryTag() // Derives category from task properties
  double getProgressPercentage()
  Widget build(BuildContext context)
}
```

### 5. CircularProgressWidget (lib/widgets/circular_progress_widget.dart)

Animated circular progress indicator with color coding.

```dart
class CircularProgressWidget extends StatelessWidget {
  final double percentage;
  final double size;
  final double strokeWidth;

  Color getProgressColor(double percentage)
  Widget build(BuildContext context)
}
```

### 6. BottomNavBarNew (lib/widgets/bottom_nav_bar_new.dart)

Custom bottom navigation with centered FAB.

```dart
class BottomNavBarNew extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final VoidCallback onFabPressed;

  Widget build(BuildContext context)
}
```

### 7. SlideUpPanel (lib/widgets/slide_up_panel.dart)

Animated slide-up panel for task creation.

```dart
class SlideUpPanel extends StatefulWidget {
  final bool isOpen;
  final VoidCallback onClose;
  final Function(String title, String category) onSubmit;

  State<SlideUpPanel> createState()
}
```

### 8. NewHomeScreen (lib/screens/new_home_screen.dart)

Main screen composing all new widgets.

```dart
class NewHomeScreen extends StatefulWidget {
  State<NewHomeScreen> createState()
}

class _NewHomeScreenState extends State<NewHomeScreen> {
  int _selectedIndex;
  bool _isPanelOpen;

  TaskStats calculateStats(List<Task> tasks)
  void _togglePanel()
  void _onNavItemTapped(int index)
  Widget build(BuildContext context)
}
```

### 9. StatsCalculator (lib/utils/stats_calculator.dart)

Utility class for calculating task statistics.

```dart
class TaskStats {
  final int ongoing;
  final int inProcess;
  final int completed;
  final int canceled;
}

class StatsCalculator {
  static TaskStats calculate(List<Task> tasks, Map<int, List<Subtask>> subtasks)
  static int countOngoing(List<Task> tasks)
  static int countInProcess(List<Task> tasks, Map<int, List<Subtask>> subtasks)
  static int countCompleted(List<Task> tasks)
  static int countCanceled(List<Task> tasks)
}
```

### 10. ProgressCalculator (lib/utils/progress_calculator.dart)

Utility class for calculating task progress.

```dart
class ProgressCalculator {
  static double calculatePercentage(Task task, List<Subtask> subtasks)
  static Color getProgressColor(double percentage)
}
```

## Data Models

The existing data models remain unchanged. The UI redesign only affects the presentation layer.

### Existing Models (unchanged)

- `Task` - Core task entity
- `Subtask` - Subtask entity
- `RepeatSettings` - Recurring task settings

### New UI Models

```dart
/// Statistics for the dashboard
class TaskStats {
  final int ongoing;
  final int inProcess;
  final int completed;
  final int canceled;

  const TaskStats({
    required this.ongoing,
    required this.inProcess,
    required this.completed,
    required this.canceled,
  });
}

/// Category options for task cards
enum TaskCategory {
  design,
  development,
  meeting,
  personal,
  other,
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Greeting Time-of-Day Consistency

_For any_ DateTime value, the greeting message returned by `getGreeting()` SHALL correctly reflect the time period:

- Hours 0-11: "Morning"
- Hours 12-16: "Afternoon"
- Hours 17-23: "Evening"

**Validates: Requirements 1.1**

### Property 2: Task Statistics Calculation Accuracy

_For any_ list of tasks with their subtasks:

- `ongoing` count SHALL equal the number of tasks where `isCompleted == false` AND `dueDate` is not past
- `inProcess` count SHALL equal the number of incomplete tasks that have at least one completed subtask but not all
- `completed` count SHALL equal the number of tasks where `isCompleted == true`
- `canceled/overdue` count SHALL equal the number of tasks where `isCompleted == false` AND `dueDate` is in the past

**Validates: Requirements 2.2, 2.3, 2.4, 2.5**

### Property 3: Subtask Count Display Accuracy

_For any_ task with associated subtasks, the displayed subtask count SHALL equal the actual number of subtasks associated with that task.

**Validates: Requirements 3.3**

### Property 4: Progress Percentage Calculation

_For any_ task with subtasks:

- Progress percentage SHALL equal `(completedSubtasks / totalSubtasks) * 100`
- _For any_ task without subtasks:
  - If `isCompleted == true`, progress SHALL be 100%
  - If `isCompleted == false`, progress SHALL be 0%

**Validates: Requirements 3.7, 3.8**

### Property 5: Progress Color Selection

_For any_ percentage value:

- If percentage is in range [0, 50], color SHALL be yellow (#FDC453)
- If percentage is in range [51, 99], color SHALL be blue (#5E92F3)
- If percentage is exactly 100, color SHALL be teal (#4FD2C2)

**Validates: Requirements 7.1, 7.2, 7.3**

## Error Handling

### UI Error States

1. **Loading State**: Display skeleton loaders while data is being fetched
2. **Empty State**: Show friendly message when no tasks exist
3. **Error State**: Display error message with retry button if data loading fails

### Input Validation

1. **Task Title**: Required field, cannot be empty or whitespace-only
2. **Category Selection**: Default to "Other" if not selected

### Animation Errors

1. **Panel Animation**: Use `AnimationController` with proper disposal
2. **Progress Animation**: Clamp values between 0 and 100

## Testing Strategy

### Dual Testing Approach

This redesign uses both unit tests and property-based tests for comprehensive coverage.

### Unit Tests

Unit tests will cover:

- Widget rendering tests for each new component
- Navigation tests for bottom navigation bar
- Panel open/close state tests
- Theme application tests

### Property-Based Tests

Property-based tests will use the `dart_quickcheck` or `glados` package for Dart/Flutter.

**Test Configuration:**

- Minimum 100 iterations per property test
- Custom generators for Task and Subtask objects

**Property Tests to Implement:**

1. **Greeting Property Test**

   - Generate random DateTime values
   - Verify greeting matches expected time period
   - Tag: `**Feature: ui-redesign, Property 1: Greeting Time-of-Day Consistency**`

2. **Statistics Calculation Property Test**

   - Generate random lists of tasks with various states
   - Verify all four stat counts are accurate
   - Tag: `**Feature: ui-redesign, Property 2: Task Statistics Calculation Accuracy**`

3. **Subtask Count Property Test**

   - Generate tasks with random numbers of subtasks
   - Verify displayed count matches actual count
   - Tag: `**Feature: ui-redesign, Property 3: Subtask Count Display Accuracy**`

4. **Progress Percentage Property Test**

   - Generate tasks with various subtask completion states
   - Verify percentage calculation is correct
   - Tag: `**Feature: ui-redesign, Property 4: Progress Percentage Calculation**`

5. **Progress Color Property Test**
   - Generate random percentage values 0-100
   - Verify color selection matches specification
   - Tag: `**Feature: ui-redesign, Property 5: Progress Color Selection**`

### Widget Tests

Widget tests will verify:

- HeaderWidget displays correct greeting
- StatsDashboard renders four cards
- TaskCardNew displays all required elements
- CircularProgressWidget renders correctly
- BottomNavBarNew has correct navigation items
- SlideUpPanel animates correctly

### Integration Tests

Integration tests will verify:

- Full home screen renders with all components
- Navigation between views works correctly
- Task creation via slide-up panel works
- Task completion updates stats and progress
