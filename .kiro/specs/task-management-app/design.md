# Design Document

## Overview

The Task Management Application is a Flutter-based mobile application that provides comprehensive task management capabilities with SQLite for data persistence. The application follows a clean architecture pattern with clear separation between UI, business logic, and data layers. The system supports task CRUD operations, recurring tasks, subtask management, progress tracking, local notifications, theme customization, and data export functionality.

The architecture emphasizes:

- Separation of concerns through layered architecture
- Reactive state management for UI updates
- Robust data persistence with SQLite
- Extensible notification system
- Flexible export capabilities

## Architecture

### High-Level Architecture

The application follows a three-layer architecture:

1. **Presentation Layer (UI)**

   - Flutter widgets and screens
   - State management (Provider/Riverpod/Bloc)
   - User input handling and validation
   - Theme management

2. **Business Logic Layer**

   - Task management services
   - Notification scheduling logic
   - Recurring task calculation
   - Progress tracking calculations
   - Export generation logic

3. **Data Layer**
   - SQLite database operations
   - Data models and entities
   - Repository pattern for data access
   - Database migrations

```mermaid
graph TB
    UI[Presentation Layer]
    BL[Business Logic Layer]
    DL[Data Layer]
    DB[(SQLite Database)]

    UI --> BL
    BL --> DL
    DL --> DB

    UI -.->|State Updates| UI
    BL -.->|Notifications| NS[Notification Service]
    BL -.->|Exports| ES[Export Service]
```

### Component Interaction Flow

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant TaskService
    participant Repository
    participant Database
    participant NotificationService

    User->>UI: Add Task
    UI->>TaskService: createTask(taskData)
    TaskService->>Repository: insert(task)
    Repository->>Database: INSERT INTO tasks
    Database-->>Repository: task_id
    Repository-->>TaskService: Task object
    TaskService->>NotificationService: scheduleNotification(task)
    NotificationService-->>TaskService: notification_id
    TaskService-->>UI: Success
    UI-->>User: Display confirmation
```

## Components and Interfaces

### 1. Task Model

```dart
class Task {
  final int? id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final DateTime? dueTime;
  final bool isCompleted;
  final RepeatSettings? repeatSettings;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Methods for task operations
  Task copyWith({...});
  Map<String, dynamic> toMap();
  factory Task.fromMap(Map<String, dynamic> map);
}

class RepeatSettings {
  final RepeatType type; // daily, weekly, custom
  final List<int>? daysOfWeek; // 1-7 for Monday-Sunday
  final DateTime? endDate;

  Map<String, dynamic> toMap();
  factory RepeatSettings.fromMap(Map<String, dynamic> map);
}

enum RepeatType { none, daily, weekly, custom }
```

### 2. Subtask Model

```dart
class Subtask {
  final int? id;
  final int taskId;
  final String title;
  final bool isCompleted;
  final int order;

  Map<String, dynamic> toMap();
  factory Subtask.fromMap(Map<String, dynamic> map);
}
```

### 3. Task Repository Interface

```dart
abstract class TaskRepository {
  Future<int> insertTask(Task task);
  Future<Task?> getTaskById(int id);
  Future<List<Task>> getAllTasks();
  Future<List<Task>> getTodayTasks();
  Future<List<Task>> getCompletedTasks();
  Future<List<Task>> getRepeatedTasks();
  Future<int> updateTask(Task task);
  Future<int> deleteTask(int id);

  Future<int> insertSubtask(Subtask subtask);
  Future<List<Subtask>> getSubtasksByTaskId(int taskId);
  Future<int> updateSubtask(Subtask subtask);
  Future<int> deleteSubtask(int id);
  Future<int> deleteSubtasksByTaskId(int taskId);
}
```

### 4. Task Service Interface

```dart
abstract class TaskService {
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(int id);
  Future<void> completeTask(int id);
  Future<void> uncompleteTask(int id);

  Future<List<Task>> getTodayTasks();
  Future<List<Task>> getCompletedTasks();
  Future<List<Task>> getRepeatedTasks();

  Future<Subtask> addSubtask(int taskId, String title);
  Future<void> completeSubtask(int subtaskId);
  Future<double> getTaskProgress(int taskId);

  Future<Task?> generateNextRecurrence(Task completedTask);
}
```

### 5. Notification Service Interface

```dart
abstract class NotificationService {
  Future<void> initialize();
  Future<int> scheduleNotification(Task task);
  Future<void> cancelNotification(int notificationId);
  Future<void> rescheduleNotification(Task task);
  Future<void> setNotificationSound(String soundPath);
}
```

### 6. Export Service Interface

```dart
abstract class ExportService {
  Future<String> exportToCSV(List<Task> tasks);
  Future<String> exportToPDF(List<Task> tasks);
  Future<void> exportViaEmail(List<Task> tasks);
}
```

### 7. Theme Service Interface

```dart
abstract class ThemeService {
  Future<void> setTheme(ThemeMode mode);
  Future<ThemeMode> getTheme();
  ThemeData getLightTheme();
  ThemeData getDarkTheme();
}
```

## Data Models

### Database Schema

```sql
-- Tasks table
CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  due_date INTEGER,
  due_time INTEGER,
  is_completed INTEGER NOT NULL DEFAULT 0,
  repeat_type TEXT,
  repeat_days_of_week TEXT,
  repeat_end_date INTEGER,
  notification_id INTEGER,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

-- Subtasks table
CREATE TABLE subtasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  task_id INTEGER NOT NULL,
  title TEXT NOT NULL,
  is_completed INTEGER NOT NULL DEFAULT 0,
  order_index INTEGER NOT NULL,
  FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
);

-- Settings table
CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

-- Indexes for performance
CREATE INDEX idx_tasks_due_date ON tasks(due_date);
CREATE INDEX idx_tasks_is_completed ON tasks(is_completed);
CREATE INDEX idx_tasks_repeat_type ON tasks(repeat_type);
CREATE INDEX idx_subtasks_task_id ON subtasks(task_id);
```

### Data Flow

1. **Task Creation Flow**

   - User inputs task data → Validation → Service layer → Repository → Database
   - On success: Schedule notification → Update UI state

2. **Task Completion Flow**

   - User marks complete → Service checks for recurring → Update database
   - If recurring: Generate next instance → Schedule new notification
   - Update UI to move task to completed view

3. **Progress Calculation Flow**
   - Subtask status change → Query all subtasks for task → Calculate percentage
   - Update UI with new progress value

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._
