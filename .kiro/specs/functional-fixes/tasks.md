# Implementation Plan

- [x] 1. Update Task model to support priority

  - [x] 1.1 Add TaskPriority enum to Task model

    - Add enum with high, medium, low values
    - Add toJson/fromJson methods for serialization
    - Update Task class to include priority field with default value of medium
    - Update Task constructor, copyWith, toMap, and fromMap methods
    - _Requirements: 8.1, 8.2_

  - [x] 1.2 Update database schema to store priority

    - Add migration to add priority column to tasks table
    - Update DatabaseHelper to handle priority field in CRUD operations
    - _Requirements: 8.2_

  - [ ]\* 1.3 Write property test for priority storage

    - **Property 20: Priority Storage**
    - **Validates: Requirements 8.2**

  - [ ]\* 1.4 Write property test for priority update
    - **Property 11: Priority Update**
    - **Validates: Requirements 3.6**

- [x] 2. Create validation service

  - [x] 2.1 Implement ValidationService class

    - Create ValidationResult class with isValid and errorMessage fields
    - Implement validateTaskTitle method (non-empty, max 200 chars)
    - Implement validateTaskDescription method
    - Implement validateDueDate method
    - Implement validateTaskCreation method for complete validation
    - _Requirements: 1.2, 1.8, 6.3_

  - [ ]\* 2.2 Write property test for title length validation

    - **Property 1: Task Title Length Validation**
    - **Validates: Requirements 1.2**

  - [ ]\* 2.3 Write property test for input validation
    - **Property 14: Input Validation Before Submission**
    - **Validates: Requirements 6.3**

- [ ] 3. Create date/time picker widget

  - [x] 3.1 Implement DateTimePickerWidget

    - Create widget with date and time selection
    - Implement date picker dialog
    - Implement time picker dialog (enabled after date selection)
    - Add callbacks for date and time changes
    - _Requirements: 1.4, 1.5, 7.1, 7.2_

  - [ ]\* 3.2 Write property test for datetime storage
    - **Property 16: DateTime Storage Completeness**
    - **Validates: Requirements 7.3**

-

- [x] 4. Create priority selector widget

  - [x] 4.1 Implement PrioritySelectorWidget

    - Create dropdown with High, Medium, Low options
    - Add color indicators for each priority (Red, Orange, Blue)
    - Add icon indicators for each priority
    - Implement onChanged callback
    - _Requirements: 1.6, 8.1_

  - [ ]\* 4.2 Write property test for high priority visual indicator
    - **Property 21: High Priority Visual Indicator**
    - **Validates: Requirements 8.3**

- [x] 5. Create enhanced slide-up panel for task creation

- [ ] 5. Create enhanced slide-up panel for task creation

  - [x] 5.1 Implement TaskCreationData model

    - Create data class with title, description, dueDate, dueTime, priority, category
    - Add validation methods
    - _Requirements: 1.1, 6.1_

  - [x] 5.2 Implement EnhancedSlideUpPanel widget

    - Create expanded panel (~450px height)
    - Add scrollable content area
    - Add title input field (required)
    - Add description text area (multi-line)
    - Integrate DateTimePickerWidget
    - Integrate PrioritySelectorWidget
    - Add category selector
    - Add form validation before submission
    - Add submit and cancel buttons
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 6.1, 6.2_

  - [ ]\* 5.3 Write property test for multi-line description

    - **Property 2: Multi-line Description Acceptance**
    - **Validates: Requirements 1.3**

  - [ ]\* 5.4 Write property test for task creation completeness

    - **Property 3: Task Creation with All Details**
    - **Validates: Requirements 1.7, 6.4**

  - [ ]\* 5.5 Write property test for panel closure after creation
    - **Property 15: Panel Closure After Creation**
    - **Validates: Requirements 6.5**

- [x] 6. Update home screen to use enhanced panel

  - [x] 6.1 Replace existing slide-up panel with EnhancedSlideUpPanel

    - Update NewHomeScreen to use EnhancedSlideUpPanel
    - Wire up task creation callback to TaskProvider
    - Handle validation errors and display messages
    - Close panel on successful creation
    - _Requirements: 1.7, 1.8, 6.4, 6.5_

-

- [x] 7. Create simplified header widget

  - [x] 7.1 Implement SimplifiedHeaderWidget

    - Remove greeting text and user name
    - Remove avatar
    - Reduce height to ~60px
    - Show only app title/logo
    - Add settings icon button
    - Implement onSettingsTap callback
    - _Requirements: 5.1, 5.2, 5.3, 5.5_

  - [x] 7.2 Update NewHomeScreen to use SimplifiedHeaderWidget

    - Replace existing header with SimplifiedHeaderWidget
    - Wire up settings navigation
    - _Requirements: 5.4_

- [x] 8. Create subtask manager widget

- [ ] 8. Create subtask manager widget

  - [x] 8.1 Implement SubtaskManagerWidget

    - Display list of subtasks with checkboxes
    - Add inline input for new subtask
    - Implement add subtask functionality
    - Implement toggle completion functionality
    - Implement delete subtask functionality (swipe or button)
    - Show subtask count and completion percentage
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6_

  - [ ]\* 8.2 Write property test for subtask creation

    - **Property 4: Subtask Creation and Association**
    - **Validates: Requirements 2.3**

  - [ ]\* 8.3 Write property test for subtask toggle

    - **Property 5: Subtask Completion Toggle**
    - **Validates: Requirements 2.4**

  - [ ]\* 8.4 Write property test for subtask deletion

    - **Property 6: Subtask Deletion**
    - **Validates: Requirements 2.5**

  - [ ]\* 8.5 Write property test for progress calculation
    - **Property 7: Progress Percentage Update**
    - **Validates: Requirements 2.6**

-

- [x] 9. Update task detail screen with full editing

  - [x] 9.1 Enhance TaskDetailScreen with edit mode

    - Add edit mode toggle button
    - Make all fields editable in edit mode
    - Integrate DateTimePickerWidget for due date editing
    - Integrate PrioritySelectorWidget for priority editing
    - Add save and cancel buttons in edit mode
    - Implement save changes functionality
    - Implement cancel editing with restoration of original values
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7_

  - [x] 9.2 Integrate SubtaskManagerWidget into TaskDetailScreen

    - Add subtask section to task detail screen
    - Wire up subtask CRUD operations to TaskProvider
    - Update progress indicator when subtasks change
    - _Requirements: 2.1, 2.6, 2.7_

  - [ ]\* 9.3 Write property test for task display completeness

    - **Property 8: Task Detail Display Completeness**
    - **Validates: Requirements 3.2**

  - [ ]\* 9.4 Write property test for task update persistence

    - **Property 9: Task Update Persistence**
    - **Validates: Requirements 3.4**

  - [ ]\* 9.5 Write property test for due date update

    - **Property 10: Due Date Update**
    - **Validates: Requirements 3.5**

  - [ ]\* 9.6 Write property test for edit cancellation

    - **Property 12: Edit Cancellation Restoration**
    - **Validates: Requirements 3.7**

  - [ ]\* 9.7 Write property test for scheduled task display
    - **Property 17: Scheduled Task Display**
    - **Validates: Requirements 7.4**

-

- [x] 10. Create settings repository and provider

  - [x] 10.1 Implement SettingsRepository

    - Create abstract SettingsRepository interface
    - Implement SettingsRepositoryImpl using SharedPreferences
    - Add getSettings, saveSetting, deleteSetting methods
    - _Requirements: 4.5_

  - [x] 10.2 Implement SettingsProvider

    - Create SettingsProvider extending ChangeNotifier
    - Add fields for themeMode, notificationsEnabled, defaultReminderTime
    - Implement loadSettings method
    - Implement setThemeMode method
    - Implement setNotificationsEnabled method
    - Implement setDefaultReminderTime method
    - _Requirements: 4.5, 4.6_

  - [ ]\* 10.3 Write property test for settings persistence
    - **Property 13: Settings Persistence**
    - **Validates: Requirements 4.5**

-

- [x] 11. Create settings screen

  - [x] 11.1 Implement SettingsScreen

    - Create screen with sections: Appearance, Notifications, Data, About
    - Add theme mode selector (Light/Dark/System)
    - Add notifications toggle
    - Add notification time preferences
    - Add export/import options
    - Add app version and about info
    - Wire up to SettingsProvider
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6_

  - [x] 11.2 Update navigation to settings screen

    - Update bottom navigation profile icon to navigate to settings
    - Update SimplifiedHeaderWidget settings icon to navigate to settings
    - _Requirements: 4.1, 5.4_

-

- [x] 12. Implement priority-based features

  - [x] 12.1 Update task card to show priority indicators

    - Add visual indicator for high-priority tasks (red accent)
    - Add distinct visual treatment for incomplete high-priority tasks
    - Update TaskCardNew widget
    - _Requirements: 8.3, 8.5_

  - [x] 12.2 Add priority sorting option

    - Add sort by priority option to task list
    - Implement priority sorting logic (high > medium > low)
    - Update TaskProvider with sorting methods
    - _Requirements: 8.4_

  - [ ]\* 12.3 Write property test for priority sorting

    - **Property 22: Priority Sorting**
    - **Validates: Requirements 8.4**

  - [ ]\* 12.4 Write property test for high priority visual treatment
    - **Property 23: High Priority Incomplete Visual Treatment**
    - **Validates: Requirements 8.5**

- [x] 13. Implement overdue detection and calendar organization

  - [x] 13.1 Add overdue detection logic

    - Update stats calculator to detect overdue tasks
    - Count overdue tasks in canceled/overdue statistics
    - _Requirements: 7.5_

  - [x] 13.2 Update calendar tab with date organization

    - Group tasks by due date in calendar view
    - Display tasks organized by date
    - _Requirements: 7.6_

  - [ ]\* 13.3 Write property test for overdue detection

    - **Property 18: Overdue Detection**
    - **Validates: Requirements 7.5**

  - [ ]\* 13.4 Write property test for calendar organization
    - **Property 19: Calendar Organization**
    - **Validates: Requirements 7.6**

-

- [ ] 14. Final integration and testing

  - [x] 14.1 Update main.dart to include SettingsProvider

    - Add SettingsProvider to MultiProvider
    - Initialize settings on app start
    - Apply theme from settings
    - _Requirements: 4.6_

  - [x] 14.2 Test complete task creation flow

    - Verify all fields are saved correctly
    - Verify validation works
    - Verify panel closes after creation
    - _Requirements: 1.7, 1.8, 6.3, 6.4, 6.5_

  - [x] 14.3 Test complete task editing flow

    - Verify all fields can be edited
    - Verify save persists changes
    - Verify cancel restores original values
    - _Requirements: 3.3, 3.4, 3.7_

  - [x] 14.4 Test subtask management

    - Verify subtask CRUD operations
    - Verify progress calculation
    - _Requirements: 2.3, 2.4, 2.5, 2.6_

  - [x] 14.5 Test settings functionality

    - Verify theme changes apply immediately
    - Verify settings persist across app restarts
    - _Requirements: 4.5, 4.6_

-

- [x] 15. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.
