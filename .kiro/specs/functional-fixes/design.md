# Design Document: Functional Fixes

## Overview

This design document outlines the implementation of critical functionality fixes for the task management application. The design focuses on enhancing the task creation panel to support full task details, implementing subtask management, adding scheduling capabilities, creating a settings screen, and simplifying the header component.

The implementation will extend the existing UI redesign components while maintaining the modern visual design.

## Architecture

The functional fixes integrate with the existing architecture:

```mermaid
graph TB
    subgraph Presentation Layer
        NewHomeScreen[New Home Screen]
        SimplifiedHeader[Simplified Header]
        EnhancedSlideUpPanel[Enhanced Slide-Up Panel]
        TaskDetailScreen[Task Detail Screen]
        SettingsScreen[Settings Screen]
        DateTimePicker[Date Time Picker]
        PrioritySelector[Priority Selector]
        SubtaskManager[Subtask Manager]
    end

    subgraph State Management
        TaskProvider[Task Provider]
        ThemeProvider[Theme Provider]
        SettingsProvider[Settings Provider]
    end

    subgraph Business Logic
        TaskService[Task Service]
        ValidationService[Validation Service]
    end

    subgraph Data Layer
        TaskRepository[Task Repository]
        SettingsRepository[Settings Repository]
        SQLiteDB[(SQLite Database)]
    end

    NewHomeScreen --> SimplifiedHeader
    NewHomeScreen --> EnhancedSlideUpPanel
    TaskDetailScreen --> SubtaskManager
    TaskDetailScreen --> DateTimePicker
    TaskDetailScreen --> PrioritySelector

    EnhancedSlideUpPanel --> DateTimePicker
    EnhancedSlideUpPanel --> PrioritySelector
    EnhancedSlideUpPanel --> ValidationService

    TaskProvider --> TaskService
    SettingsScreen --> SettingsProvider
    TaskService --> TaskRepository
    SettingsProvider --> SettingsRepository
    TaskRepository --> SQLiteDB
    SettingsRepository --> SQLiteDB
```

## Components and Interfaces

### 1. SimplifiedHeaderWidget (lib/widgets/simplified_header_widget.dart)

Minimal header with app title and settings button.

```dart
class SimplifiedHeaderWidget extends StatelessWidget {
  final VoidCallback onSettingsTap;

  const SimplifiedHeaderWidget({
    required this.onSettingsTap,
  });

  Widget build(BuildContext context)
}
```

**Key Changes:**

- Remove greeting text and user name
- Remove avatar
- Reduce height from ~120px to ~60px
- Show only app title/logo and settings icon

### 2. EnhancedSlideUpPanel (lib/widgets/enhanced_slide_up_panel.dart)

Extended task creation panel with all task properties.

```dart
class EnhancedSlideUpPanel extends StatefulWidget {
  final bool isOpen;
  final VoidCallback onClose;
  final Function(TaskCreationData data) onSubmit;

  State<EnhancedSlideUpPanel> createState()
}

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
}

enum TaskPriority {
  high,
  medium,
  low,
}
```

**Features:**

- Expanded height (~450px) to fit all fields
- Scrollable content area
- Title input field (required)
- Description text area (optional, multi-line)
- Due date picker button
- Time picker button (enabled after date selection)
- Priority selector dropdown
- Category selector dropdown
- Form validation before submission

### 3. DateTimePickerWidget (lib/widgets/date_time_picker_widget.dart)

Reusable date and time picker component.

```dart
class DateTimePickerWidget extends StatelessWidget {
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final Function(DateTime?) onDateChanged;
  final Function(TimeOfDay?) onTimeChanged;
  final bool enableTime;

  Future<void> _showDatePicker(BuildContext context)
  Future<void> _showTimePicker(BuildContext context)
  Widget build(BuildContext context)
}
```

### 4. PrioritySelectorWidget (lib/widgets/priority_selector_widget.dart)

Priority selection dropdown with visual indicators.

```dart
class PrioritySelectorWidget extends StatelessWidget {
  final TaskPriority selectedPriority;
  final Function(TaskPriority) onChanged;

  Color getPriorityColor(TaskPriority priority)
  IconData getPriorityIcon(TaskPriority priority)
  Widget build(BuildContext context)
}
```

**Priority Colors:**

- High: Red (#EF4444)
- Medium: Orange (#F59E0B)
- Low: Blue (#3B82F6)

### 5. SubtaskManagerWidget (lib/widgets/subtask_manager_widget.dart)

Subtask list with add/edit/delete capabilities.

```dart
class SubtaskManagerWidget extends StatefulWidget {
  final int taskId;
  final List<Subtask> subtasks;
  final Function(String title) onAdd;
  final Function(Subtask subtask) onToggle;
  final Function(Subtask subtask) onDelete;

  State<SubtaskManagerWidget> createState()
}
```

**Features:**

- Display list of subtasks with checkboxes
- Add new subtask with inline input
- Toggle subtask completion
- Delete subtask with swipe or button
- Show subtask count and completion percentage

### 6. Enhanced TaskDetailScreen (lib/screens/task_detail_screen.dart)

Updated task detail screen with full editing capabilities.

```dart
class TaskDetailScreen extends StatefulWidget {
  final int taskId;

  State<TaskDetailScreen> createState()
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  bool _isEditing = false;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  DateTime? _selectedDueDate;
  TimeOfDay? _selectedDueTime;
  TaskPriority _selectedPriority;

  void _toggleEditMode()
  Future<void> _saveChanges()
  void _cancelEditing()
  Widget build(BuildContext context)
}
```

**Features:**

- View mode showing all task details
- Edit mode with editable fields
- Subtask manager section
- Save/Cancel buttons in edit mode
- Delete task option

### 7. SettingsScreen (lib/screens/settings_screen.dart)

New settings screen for app configuration.

```dart
class SettingsScreen extends StatelessWidget {
  Widget build(BuildContext context)
}

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  Widget build(BuildContext context)
}

class SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  Widget build(BuildContext context)
}
```

**Settings Sections:**

1. **Appearance**

   - Theme mode (Light/Dark/System)
   - Accent color selection

2. **Notifications**

   - Enable/disable notifications
   - Notification time preferences
   - Reminder settings

3. **Data**

   - Export tasks
   - Import tasks
   - Clear completed tasks

4. **About**
   - App version
   - Privacy policy
   - Terms of service

### 8. SettingsProvider (lib/providers/settings_provider.dart)

State management for app settings.

```dart
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;

  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  TimeOfDay _defaultReminderTime = TimeOfDay(hour: 9, minute: 0);

  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  TimeOfDay get defaultReminderTime => _defaultReminderTime;

  Future<void> loadSettings()
  Future<void> setThemeMode(ThemeMode mode)
  Future<void> setNotificationsEnabled(bool enabled)
  Future<void> setDefaultReminderTime(TimeOfDay time)
}
```

### 9. SettingsRepository (lib/repositories/settings_repository.dart)

Data persistence for settings.

```dart
abstract class SettingsRepository {
  Future<Map<String, dynamic>> getSettings();
  Future<void> saveSetting(String key, dynamic value);
  Future<void> deleteSetting(String key);
}

class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences _prefs;

  Future<Map<String, dynamic>> getSettings()
  Future<void> saveSetting(String key, dynamic value)
  Future<void> deleteSetting(String key)
}
```

### 10. ValidationService (lib/services/validation_service.dart)

Input validation for task creation and editing.

```dart
class ValidationService {
  static ValidationResult validateTaskTitle(String title)
  static ValidationResult validateTaskDescription(String description)
  static ValidationResult validateDueDate(DateTime? dueDate)
  static ValidationResult validateTaskCreation(TaskCreationData data)
}

class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  factory ValidationResult.valid() => ValidationResult(isValid: true);
  factory ValidationResult.invalid(String message) =>
      ValidationResult(isValid: false, errorMessage: message);
}
```

## Data Models

### Updated Task Model

The existing Task model needs to support priority:

```dart
enum TaskPriority {
  high,
  medium,
  low;

  String toJson() => name;
  static TaskPriority fromJson(String json) =>
      TaskPriority.values.firstWhere((e) => e.name == json);
}

// Add to Task class:
class Task {
  // ... existing fields ...
  final TaskPriority priority;

  // Update constructor and methods
}
```

### Settings Model

```dart
class AppSettings {
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final TimeOfDay defaultReminderTime;
  final String accentColor;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = true,
    this.defaultReminderTime = const TimeOfDay(hour: 9, minute: 0),
    this.accentColor = '#FF7F57',
  });

  Map<String, dynamic> toJson()
  factory AppSettings.fromJson(Map<String, dynamic> json)
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Task Title Length Validation

_For any_ string input to the task title field, if the string length is <= 200 characters, it should be accepted; if the string length is > 200 characters, it should be rejected or truncated to 200 characters.

**Validates: Requirements 1.2**

### Property 2: Multi-line Description Acceptance

_For any_ string containing newline characters, the description field should accept and preserve the multi-line formatting.

**Validates: Requirements 1.3**

### Property 3: Task Creation with All Details

_For any_ valid TaskCreationData (with non-empty title), creating a task should result in a task stored in the database with all provided fields (title, description, dueDate, dueTime, priority, category) matching the input data.

**Validates: Requirements 1.7, 6.4**

### Property 4: Subtask Creation and Association

_For any_ valid subtask title and parent task ID, creating a subtask should result in the subtask being stored in the database and associated with the correct parent task.

**Validates: Requirements 2.3**

### Property 5: Subtask Completion Toggle

_For any_ subtask, toggling its completion status should result in the isCompleted field being inverted (true → false or false → true) in the database.

**Validates: Requirements 2.4**

### Property 6: Subtask Deletion

_For any_ subtask, deleting it should result in the subtask no longer appearing in the database or in the parent task's subtask list.

**Validates: Requirements 2.5**

### Property 7: Progress Percentage Update

_For any_ task with subtasks, when subtasks are modified (added, completed, or deleted), the calculated progress percentage should equal (completedSubtasks / totalSubtasks) \* 100.

**Validates: Requirements 2.6**

### Property 8: Task Detail Display Completeness

_For any_ task, when viewing the task detail screen, all task fields (title, description, dueDate, priority, subtasks) should be displayed in the UI.

**Validates: Requirements 3.2**

### Property 9: Task Update Persistence

_For any_ task and any valid modifications to its fields, saving the changes should result in the updated values being stored in the database and retrievable on subsequent loads.

**Validates: Requirements 3.4**

### Property 10: Due Date Update

_For any_ task and any valid DateTime value, updating the task's due date should result in the new due date being stored and reflected in the task's scheduling.

**Validates: Requirements 3.5**

### Property 11: Priority Update

_For any_ task and any TaskPriority value (high, medium, low), updating the task's priority should result in the new priority being stored in the database.

**Validates: Requirements 3.6**

### Property 12: Edit Cancellation Restoration

_For any_ task and any modifications made in edit mode, canceling the edit should result in all fields returning to their original values before editing began.

**Validates: Requirements 3.7**

### Property 13: Settings Persistence

_For any_ setting change (theme mode, notifications enabled, reminder time), the new value should be immediately saved and retrievable on app restart.

**Validates: Requirements 4.5**

### Property 14: Input Validation Before Submission

_For any_ TaskCreationData, the validation service should return isValid = true only if the title is non-empty and non-whitespace, and all other fields meet their constraints.

**Validates: Requirements 6.3**

### Property 15: Panel Closure After Creation

_For any_ successful task creation, the slide-up panel should close and the newly created task should appear in the task list.

**Validates: Requirements 6.5**

### Property 16: DateTime Storage Completeness

_For any_ selected date and time combination, the stored task should preserve both the date and time components accurately.

**Validates: Requirements 7.3**

### Property 17: Scheduled Task Display

_For any_ task with a due date and time, the task detail view should display both the date and time in a human-readable format.

**Validates: Requirements 7.4**

### Property 18: Overdue Detection

_For any_ task with a due date in the past and isCompleted = false, the task should be counted in the canceled/overdue statistics.

**Validates: Requirements 7.5**

### Property 19: Calendar Organization

_For any_ list of tasks with due dates, when displayed in the calendar tab, tasks should be grouped by their due date with all tasks for the same date appearing together.

**Validates: Requirements 7.6**

### Property 20: Priority Storage

_For any_ TaskPriority value (high, medium, low), when assigned to a task, the priority should be stored in the database and retrievable.

**Validates: Requirements 8.2**

### Property 21: High Priority Visual Indicator

_For any_ task with priority = high, the task card should display a visual indicator (color, icon, or badge) distinguishing it from medium and low priority tasks.

**Validates: Requirements 8.3**

### Property 22: Priority Sorting

_For any_ list of tasks, when sorted by priority, all high-priority tasks should appear before medium-priority tasks, and all medium-priority tasks should appear before low-priority tasks.

**Validates: Requirements 8.4**

### Property 23: High Priority Incomplete Visual Treatment

_For any_ task with priority = high and isCompleted = false, the task card should display with a distinct visual treatment (e.g., red accent, bold border).

**Validates: Requirements 8.5**

## Error Handling

### Input Validation Errors

1. **Empty Title**: Display error message "Task title cannot be empty"
2. **Title Too Long**: Truncate to 200 characters or show warning
3. **Invalid Date**: Display error message "Please select a valid date"
4. **Invalid Time**: Display error message "Please select a valid time"

### Data Persistence Errors

1. **Database Write Failure**: Show error toast and retry option
2. **Database Read Failure**: Show error state with reload button
3. **Subtask Operation Failure**: Show error message and revert UI state

### Navigation Errors

1. **Missing Task ID**: Navigate back to home screen with error message
2. **Task Not Found**: Show error state with option to return home

### Settings Errors

1. **Settings Load Failure**: Use default settings and show warning
2. **Settings Save Failure**: Show error toast and retry option

## Testing Strategy

### Dual Testing Approach

This implementation uses both unit tests and property-based tests for comprehensive coverage.

### Unit Tests

Unit tests will cover:

- Widget rendering for new components (SimplifiedHeader, EnhancedSlideUpPanel, SettingsScreen)
- Navigation flows (settings navigation, task detail navigation)
- UI state changes (edit mode toggle, panel open/close)
- Form validation edge cases (empty inputs, boundary values)

### Property-Based Tests

Property-based tests will use the `dart_quickcheck` or `glados` package for Dart/Flutter.

**Test Configuration:**

- Minimum 100 iterations per property test
- Custom generators for Task, Subtask, TaskCreationData, and DateTime objects

**Property Tests to Implement:**

1. **Title Length Validation Test**

   - Generate random strings of various lengths
   - Verify acceptance/rejection based on length
   - Tag: `**Feature: functional-fixes, Property 1: Task Title Length Validation**`

2. **Multi-line Description Test**

   - Generate strings with random newline placements
   - Verify preservation of formatting
   - Tag: `**Feature: functional-fixes, Property 2: Multi-line Description Acceptance**`

3. **Task Creation Completeness Test**

   - Generate random valid TaskCreationData
   - Verify all fields are stored correctly
   - Tag: `**Feature: functional-fixes, Property 3: Task Creation with All Details**`

4. **Subtask Association Test**

   - Generate random subtasks and parent tasks
   - Verify correct association
   - Tag: `**Feature: functional-fixes, Property 4: Subtask Creation and Association**`

5. **Subtask Toggle Test**

   - Generate random subtasks with various completion states
   - Verify toggle inverts state correctly
   - Tag: `**Feature: functional-fixes, Property 5: Subtask Completion Toggle**`

6. **Subtask Deletion Test**

   - Generate random subtasks
   - Verify deletion removes from database
   - Tag: `**Feature: functional-fixes, Property 6: Subtask Deletion**`

7. **Progress Calculation Test**

   - Generate tasks with random subtask completion states
   - Verify progress percentage calculation
   - Tag: `**Feature: functional-fixes, Property 7: Progress Percentage Update**`

8. **Task Display Completeness Test**

   - Generate random tasks with all fields populated
   - Verify all fields appear in UI
   - Tag: `**Feature: functional-fixes, Property 8: Task Detail Display Completeness**`

9. **Task Update Persistence Test**

   - Generate random task modifications
   - Verify updates are saved to database
   - Tag: `**Feature: functional-fixes, Property 9: Task Update Persistence**`

10. **Due Date Update Test**

    - Generate random DateTime values
    - Verify due date updates are stored
    - Tag: `**Feature: functional-fixes, Property 10: Due Date Update**`

11. **Priority Update Test**

    - Test all three priority values
    - Verify priority updates are stored
    - Tag: `**Feature: functional-fixes, Property 11: Priority Update**`

12. **Edit Cancellation Test**

    - Generate random edits
    - Verify cancellation restores original values
    - Tag: `**Feature: functional-fixes, Property 12: Edit Cancellation Restoration**`

13. **Settings Persistence Test**

    - Generate random setting changes
    - Verify persistence across app restarts
    - Tag: `**Feature: functional-fixes, Property 13: Settings Persistence**`

14. **Validation Test**

    - Generate random valid and invalid inputs
    - Verify validation logic
    - Tag: `**Feature: functional-fixes, Property 14: Input Validation Before Submission**`

15. **Panel Closure Test**

    - Generate random valid tasks
    - Verify panel closes and task appears
    - Tag: `**Feature: functional-fixes, Property 15: Panel Closure After Creation**`

16. **DateTime Storage Test**

    - Generate random date/time combinations
    - Verify complete datetime storage
    - Tag: `**Feature: functional-fixes, Property 16: DateTime Storage Completeness**`

17. **Scheduled Task Display Test**

    - Generate random scheduled tasks
    - Verify datetime display formatting
    - Tag: `**Feature: functional-fixes, Property 17: Scheduled Task Display**`

18. **Overdue Detection Test**

    - Generate tasks with various due dates
    - Verify overdue status calculation
    - Tag: `**Feature: functional-fixes, Property 18: Overdue Detection**`

19. **Calendar Organization Test**

    - Generate random tasks with due dates
    - Verify grouping by date
    - Tag: `**Feature: functional-fixes, Property 19: Calendar Organization**`

20. **Priority Storage Test**

    - Test all three priority values
    - Verify storage and retrieval
    - Tag: `**Feature: functional-fixes, Property 20: Priority Storage**`

21. **High Priority Indicator Test**

    - Generate random high-priority tasks
    - Verify visual indicator presence
    - Tag: `**Feature: functional-fixes, Property 21: High Priority Visual Indicator**`

22. **Priority Sorting Test**

    - Generate random task lists with mixed priorities
    - Verify sorting order
    - Tag: `**Feature: functional-fixes, Property 22: Priority Sorting**`

23. **High Priority Visual Treatment Test**
    - Generate random incomplete high-priority tasks
    - Verify distinct visual treatment
    - Tag: `**Feature: functional-fixes, Property 23: High Priority Incomplete Visual Treatment**`

### Integration Tests

Integration tests will verify:

- Complete task creation flow from panel to database
- Task editing flow with all field types
- Subtask management within task detail screen
- Settings changes affecting app behavior
- Navigation between all screens
- Theme changes applying throughout app

### Widget Tests

Widget tests will verify:

- SimplifiedHeaderWidget renders correctly
- EnhancedSlideUpPanel displays all input fields
- DateTimePickerWidget shows correct pickers
- PrioritySelectorWidget displays all options
- SubtaskManagerWidget handles CRUD operations
- SettingsScreen displays all sections
