# Implementation Plan

- [x] 1. Set up project structure and dependencies

  - Initialize Flutter project with proper folder structure (lib/models, lib/services, lib/repositories, lib/screens, lib/widgets)
  - Add required dependencies to pubspec.yaml: sqflite, path, flutter_local_notifications, provider/riverpod, pdf, csv, intl
  - Configure Android and iOS permissions for notifications and file access
  - _Requirements: 1.1, 1.2, 11.1_

- [x] 2. Implement core data models

  - [x] 2.1 Create Task model with serialization

    - Implement Task class with all properties (id, title, description, dueDate, dueTime, isCompleted, repeatSettings, createdAt, updatedAt)
    - Add toMap() and fromMap() methods for database serialization
    - Implement copyWith() method for immutable updates
    - _Requirements: 1.1, 1.2, 3.1_

  - [x] 2.2 Create RepeatSettings model

    - Implement RepeatSettings class with RepeatType enum (none, daily, weekly)
    - Add daysOfWeek list for weekly repeats
    - Implement serialization methods
    - _Requirements: 5.1, 5.2_

  - [x] 2.3 Create Subtask model

    - Implement Subtask class with id, taskId, title, isCompleted, order properties
    - Add serialization methods
    - _Requirements: 6.1, 6.2_

- [x] 3. Implement database layer

  - [x] 3.1 Create database helper class

    - Implement DatabaseHelper singleton with database initialization
    - Create database schema with tasks, subtasks, and settings tables
    - Add indexes for performance optimization
    - Implement database migration logic
    - _Requirements: 11.1, 11.2_

  - [ ]\* 3.2 Write property test for database initialization

    - **Property: Database schema creation**
    - **Validates: Requirements 11.1**

  - [x] 3.3 Implement TaskRepository

    - Create TaskRepository class implementing all CRUD operations
    - Implement insertTask, getTaskById, getAllTasks, getTodayTasks, getCompletedTasks, getRepeatedTasks
    - Implement updateTask and deleteTask methods
    - Add subtask operations: insertSubtask, getSubtasksByTaskId, updateSubtask, deleteSubtask, deleteSubtasksByTaskId
    - _Requirements: 1.4, 2.2, 3.1, 6.1_

  - [ ]\* 3.4 Write property test for task persistence round-trip

    - **Property 4: Task persistence round-trip**
    - **Validates: Requirements 1.4**

  - [ ]\* 3.5 Write property test for cascading subtask deletion
    - **Property 10: Cascading subtask deletion**
    - **Validates: Requirements 3.3**

- [x] 4. Implement business logic services

  - [x] 4.1 Create TaskService

    - Implement createTask method with validation
    - Implement updateTask and deleteTask methods
    - Implement completeTask and uncompleteTask methods
    - Add methods for getTodayTasks, getCompletedTasks, getRepeatedTasks
    - _Requirements: 1.1, 1.3, 2.1, 3.1, 4.1_

  - [ ]\* 4.2 Write property test for task creation with valid title

    - **Property 1: Task creation with valid title**
    - **Validates: Requirements 1.1**

  - [ ]\* 4.3 Write property test for empty title rejection

    - **Property 3: Empty title rejection**
    - **Validates: Requirements 1.3**

  - [ ]\* 4.4 Write property test for task deletion

    - **Property 9: Task deletion removes from database**
    - **Validates: Requirements 3.1**

  - [x] 4.5 Implement recurring task logic

    - Add generateNextRecurrence method to calculate next occurrence date
    - Implement daily recurrence calculation
    - Implement weekly recurrence calculation with specific days
    - Integrate recurrence generation with task completion
    - _Requirements: 4.3, 5.1, 5.2, 5.3_

  - [ ]\* 4.6 Write property test for daily recurrence calculation

    - **Property 13: Daily recurrence calculation**
    - **Validates: Requirements 5.1**

  - [ ]\* 4.7 Write property test for weekly recurrence calculation

    - **Property 14: Weekly recurrence calculation**
    - **Validates: Requirements 5.2**

  - [ ]\* 4.8 Write property test for recurring task instance generation

    - **Property 12: Recurring task instance generation**
    - **Validates: Requirements 4.3**

  - [x] 4.9 Implement subtask and progress tracking

    - Add addSubtask method to TaskService
    - Implement completeSubtask method
    - Create getTaskProgress method to calculate completion percentage
    - _Requirements: 6.1, 6.2, 6.3_

  - [ ]\* 4.10 Write property test for progress calculation

    - **Property 15: Progress calculation on subtask completion**
    - **Validates: Requirements 6.2**

  - [ ]\* 4.11 Write property test for 100% completion
    - **Property 16: Full completion at 100%**
    - **Validates: Requirements 6.3**

- [x] 5. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [x] 6. Implement notification service

  - [x] 6.1 Create NotificationService

    - Initialize flutter_local_notifications plugin
    - Implement scheduleNotification method for tasks with due dates
    - Implement cancelNotification method
    - Implement rescheduleNotification for task updates
    - Add setNotificationSound method for custom sounds
    - _Requirements: 7.1, 7.3, 7.5_

  - [ ]\* 6.2 Write unit tests for notification scheduling
    - Test notification scheduling for tasks with due dates
    - Test notification cancellation on task deletion
    - Test notification rescheduling on due date changes
    - _Requirements: 7.1, 7.3, 7.5_

- [x] 7. Implement theme service

  - [x] 7.1 Create ThemeService

    - Implement setTheme and getTheme methods
    - Create getLightTheme and getDarkTheme methods with custom theme data
    - Persist theme preference to database settings table
    - _Requirements: 8.1, 8.2, 8.3, 8.5_

  - [ ]\* 7.2 Write property test for theme preference persistence
    - **Property 17: Theme preference persistence**
    - **Validates: Requirements 8.3**

- [x] 8. Implement export service

  - [x] 8.1 Create ExportService

    - Implement exportToCSV method to generate CSV files
    - Implement exportToPDF method using pdf package
    - Implement exportViaEmail method to open email client
    - Ensure all task properties are included in exports
    - _Requirements: 9.1, 9.2, 9.3, 9.4_

  - [ ]\* 8.2 Write property test for CSV export completeness

    - **Property 18: CSV export completeness**
    - **Validates: Requirements 9.1, 9.4**

  - [ ]\* 8.3 Write unit tests for PDF export
    - Test PDF generation with various task sets
    - Verify PDF contains all task data
    - _Requirements: 9.2, 9.4_

- [ ] 9. Implement state management

  - [x] 9.1 Set up state management solution

    - Choose and configure Provider/Riverpod/Bloc
    - Create TaskProvider/Notifier for task state
    - Create ThemeProvider for theme state
    - Implement reactive state updates for UI
    - _Requirements: 1.5, 2.3, 4.2, 10.1, 10.2, 10.3_

  - [ ]\* 9.2 Write property test for view filtering correctness
    - **Property 19: View filtering correctness**
    - **Validates: Requirements 10.4**

- [x] 10. Build UI screens and widgets

  - [x] 10.1 Create main navigation structure

    - Implement bottom navigation or drawer with three main views
    - Create Today Task, Completed Task, and Repeated Task screens
    - Add app bar with theme toggle and export options
    - _Requirements: 10.1, 10.2, 10.3, 10.4_

  - [x] 10.2 Create task list widgets

    - Implement TaskListView widget for displaying tasks
    - Create TaskCard widget with title, description, due date display
    - Add swipe actions for delete and complete
    - Implement empty state widgets for each view
    - _Requirements: 10.1, 10.2, 10.3, 10.4_

  - [ ]\* 10.3 Write property test for today view categorization

    - **Property 5: Today view categorization**
    - **Validates: Requirements 1.5**

  - [ ]\* 10.4 Write property test for view membership after due date change

    - **Property 8: View membership after due date change**
    - **Validates: Requirements 2.3**

  - [x] 10.5 Create task form screen

    - Implement AddTaskScreen with form fields for title, description, due date, due time
    - Add repeat settings selector (none, daily, weekly with day selection)
    - Implement form validation with error messages
    - Create EditTaskScreen reusing form components
    - _Requirements: 1.1, 1.2, 1.3, 2.1, 2.2, 5.1, 5.2_

  - [ ]\* 10.6 Write property test for optional field persistence

    - **Property 2: Optional field persistence**
    - **Validates: Requirements 1.2**

  - [ ]\* 10.7 Write property test for task title update

    - **Property 6: Task title update**
    - **Validates: Requirements 2.1**

  - [ ]\* 10.8 Write property test for task property update persistence

    - **Property 7: Task property update persistence**
    - **Validates: Requirements 2.2**

  - [x] 10.9 Create subtask management UI

    - Add subtask list widget within task detail view
    - Implement add subtask button and input field
    - Create progress bar widget showing completion percentage
    - Add subtask completion checkboxes
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

  - [x] 10.10 Create task detail screen

    - Implement TaskDetailScreen showing full task information
    - Display subtasks with progress bar
    - Add edit and delete buttons
    - Show recurring task information
    - _Requirements: 2.4, 6.4_

  - [x] 10.11 Implement theme toggle

    - Add theme toggle button in app bar or settings
    - Apply theme changes reactively across all screens
    - _Requirements: 8.1, 8.2, 8.5_

  - [x] 10.12 Create export UI

    - Add export menu with CSV, PDF, and email options
    - Implement file picker/share dialog for exports
    - Show loading indicators during export generation
    - _Requirements: 9.1, 9.2, 9.3, 9.5_

- [x] 11. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [x] 12. Implement date and time utilities

  - [x] 12.1 Create date utility functions

    - Implement isToday function to check if date matches current date
    - Create getNextOccurrence function for recurring tasks
    - Add date formatting utilities using intl package
    - _Requirements: 1.5, 5.3, 5.4_

  - [ ]\* 12.2 Write unit tests for date utilities
    - Test isToday with various dates
    - Test getNextOccurrence for daily and weekly repeats
    - Test edge cases (month boundaries, year boundaries)
    - _Requirements: 5.1, 5.2, 5.3_

- [x] 13. Implement validation utilities

  - [x] 13.1 Create validation functions

    - Implement validateTaskTitle function (non-empty, non-whitespace)
    - Create validateDueDate function
    - Add validateRepeatSettings function
    - _Requirements: 1.3_

  - [ ]\* 13.2 Write unit tests for validation
    - Test title validation with empty strings, whitespace, valid titles
    - Test date validation with past dates, null dates
    - _Requirements: 1.3_

- [x] 14. Integrate all components

  - [x] 14.1 Wire up task creation flow

    - Connect AddTaskScreen to TaskService
    - Integrate notification scheduling on task creation
    - Update UI state after task creation
    - Navigate back to appropriate view
    - _Requirements: 1.1, 1.2, 1.4, 1.5, 7.1_

  - [x] 14.2 Wire up task editing flow

    - Connect EditTaskScreen to TaskService
    - Handle notification rescheduling on due date changes
    - Update view membership on property changes
    - _Requirements: 2.1, 2.2, 2.3, 7.3_

  - [x] 14.3 Wire up task deletion flow

    - Connect delete actions to TaskService
    - Ensure notification cancellation
    - Ensure cascading subtask deletion
    - Update UI state
    - _Requirements: 3.1, 3.2, 3.3, 3.4_

  - [x] 14.4 Wire up task completion flow

    - Connect completion actions to TaskService
    - Handle recurring task generation
    - Move task to completed view
    - Cancel notifications for completed tasks
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 7.5_

  - [ ]\* 14.5 Write property test for completion status persistence

    - **Property 11: Completion status persistence**
    - **Validates: Requirements 4.1**

  - [x] 14.5 Wire up subtask management

    - Connect subtask UI to TaskService
    - Update progress bar on subtask completion
    - Handle subtask deletion with progress recalculation
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

  - [x] 14.6 Wire up theme switching

    - Connect theme toggle to ThemeService
    - Apply theme changes across app
    - Persist theme preference
    - _Requirements: 8.1, 8.2, 8.3, 8.5_

  - [x] 14.7 Wire up export functionality

    - Connect export menu to ExportService
    - Handle file saving and sharing
    - Show success/error messages
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [x] 15. Handle app lifecycle and initialization

  - [x] 15.1 Implement app initialization

    - Initialize database on first app launch
    - Load saved theme preference on startup
    - Initialize notification service
    - Load tasks from database
    - _Requirements: 11.1, 11.3, 8.5_

  - [x] 15.2 Handle app state restoration

    - Persist app state on background
    - Restore state on app resume
    - Refresh today's tasks on date change
    - _Requirements: 11.3, 5.4_

- [x] 16. Polish and error handling

  - [x] 16.1 Add error handling throughout app

    - Implement try-catch blocks for database operations
    - Show user-friendly error messages
    - Add loading states for async operations
    - Handle permission denials gracefully
    - _Requirements: 11.4_

  - [x] 16.2 Add input validation feedback

    - Show validation errors in forms
    - Disable submit buttons when form is invalid
    - Provide helpful validation messages
    - _Requirements: 1.3_

  - [x] 16.3 Improve UI/UX

    - Add animations for task completion
    - Implement smooth transitions between views
    - Add confirmation dialogs for destructive actions
    - Improve accessibility (labels, contrast, font sizes)
    - _Requirements: General UX_

- [ ] 17. Final checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [ ]\* 18. Write integration tests

  - [ ]\* 18.1 Write end-to-end task workflow tests

    - Test complete task lifecycle: create → view → edit → complete
    - Test recurring task workflow: create → complete → verify new instance
    - _Requirements: 1.1, 2.1, 4.1, 4.3_

  - [ ]\* 18.2 Write notification integration tests

    - Test notification scheduling on task creation
    - Test notification cancellation on task deletion
    - Test notification rescheduling on due date change
    - _Requirements: 7.1, 7.3, 7.5_

  - [ ]\* 18.3 Write database integration tests
    - Test data persistence across app restarts
    - Test concurrent operations
    - Test database migration scenarios
    - _Requirements: 11.1, 11.2, 11.3_

- [ ]\* 19. Write widget tests

  - [ ]\* 19.1 Write task list view tests

    - Test task display in each view
    - Test filtering logic
    - Test empty states
    - _Requirements: 10.1, 10.2, 10.3, 10.4_

  - [ ]\* 19.2 Write task form tests

    - Test form validation
    - Test form submission
    - Test date picker interaction
    - _Requirements: 1.1, 1.2, 1.3, 2.1_

  - [ ]\* 19.3 Write progress indicator tests
    - Test progress bar display
    - Test progress updates on subtask completion
    - _Requirements: 6.2, 6.3, 6.4_
