# Implementation Plan

- [x] 1. Set up theme and styling foundation

  - [x] 1.1 Create AppTheme class with all design colors and constants

    - Create `lib/theme/app_theme.dart` with color definitions, typography, and border radius constants
    - Define light theme configuration matching Design.html
    - Include stats card colors (blue, yellow, teal, red) and progress colors
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

  - [x] 1.2 Add Plus Jakarta Sans font to the project

    - Update `pubspec.yaml` to include google_fonts package
    - Configure font family in AppTheme
    - _Requirements: 6.5_

- [x] 2. Implement utility classes for calculations

  - [x] 2.1 Create StatsCalculator utility class

    - Create `lib/utils/stats_calculator.dart`
    - Implement `TaskStats` data class
    - Implement `countOngoing()`, `countInProcess()`, `countCompleted()`, `countCanceled()` methods
    - _Requirements: 2.2, 2.3, 2.4, 2.5_

  - [ ]\* 2.2 Write property test for task statistics calculation
    - **Property 2: Task Statistics Calculation Accuracy**
    - **Validates: Requirements 2.2, 2.3, 2.4, 2.5**
  - [x] 2.3 Create ProgressCalculator utility class

    - Create `lib/utils/progress_calculator.dart`
    - Implement `calculatePercentage()` method for subtask-based progress
    - Implement `getProgressColor()` method with color thresholds
    - _Requirements: 3.7, 3.8, 7.1, 7.2, 7.3_

  - [ ]\* 2.4 Write property test for progress percentage calculation
    - **Property 4: Progress Percentage Calculation**
    - **Validates: Requirements 3.7, 3.8**
  - [ ]\* 2.5 Write property test for progress color selection
    - **Property 5: Progress Color Selection**
    - **Validates: Requirements 7.1, 7.2, 7.3**

- [x] 3. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [x] 4. Implement header component

  - [x] 4.1 Create HeaderWidget with greeting logic

    - Create `lib/widgets/header_widget.dart`
    - Implement `getGreeting()` method returning Morning/Afternoon/Evening based on current hour
    - Build header layout with avatar, greeting text, subtitle, and menu button
    - _Requirements: 1.1, 1.2, 1.3, 1.4_

  - [ ]\* 4.2 Write property test for greeting time-of-day
    - **Property 1: Greeting Time-of-Day Consistency**
    - **Validates: Requirements 1.1**

- [x] 5. Implement stats dashboard component

  - [x] 5.1 Create StatsCard widget

    - Create individual stat card widget with icon, title, count, and colored background
    - Implement hover/press animations
    - _Requirements: 2.1_

  - [x] 5.2 Create StatsDashboard widget

    - Create `lib/widgets/stats_dashboard.dart`
    - Build 2x2 grid layout with four StatsCard widgets
    - Connect to StatsCalculator for count values
    - _Requirements: 2.1, 2.6_

- [x] 6. Implement circular progress widget

  - [x] 6.1 Create CircularProgressWidget

    - Create `lib/widgets/circular_progress_widget.dart`
    - Implement custom painter for circular progress ring
    - Add percentage text in center
    - Integrate color selection from ProgressCalculator
    - Add smooth animation for progress changes
    - _Requirements: 3.4, 7.1, 7.2, 7.3, 7.4, 7.5_

- [x] 7. Implement new task card component

  - [x] 7.1 Create TaskCardNew widget

    - Create `lib/widgets/task_card_new.dart`
    - Build card layout with completion circle, title, category tag, subtask count
    - Integrate CircularProgressWidget for progress display
    - Implement completed state styling (opacity, strikethrough)
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6_

  - [ ]\* 7.2 Write property test for subtask count display
    - **Property 3: Subtask Count Display Accuracy**
    - **Validates: Requirements 3.3**

- [x] 8. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

-

- [x] 9. Implement bottom navigation bar

  - [x] 9.1 Create BottomNavBarNew widget

    - Create `lib/widgets/bottom_nav_bar_new.dart`
    - Build custom bottom bar with four navigation icons
    - Implement centered FAB with orange color and shadow
    - Add active state highlighting for selected icon
    - _Requirements: 4.1, 4.2, 4.3, 4.4_

- [x] 10. Implement slide-up panel

  - [x] 10.1 Create SlideUpPanel widget

    - Create `lib/widgets/slide_up_panel.dart`
    - Implement slide animation with AnimationController
    - Build panel content with title input and category dropdown
    - Add backdrop with tap-to-close functionality
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.7, 5.8_

  - [x] 10.2 Implement FAB rotation animation

    - Add 45-degree rotation when panel is open
    - Sync rotation with panel open/close state
    - _Requirements: 5.3_

- [x] 11. Implement new home screen

  - [x] 11.1 Create NewHomeScreen composing all components

    - Create `lib/screens/new_home_screen.dart`
    - Compose HeaderWidget, StatsDashboard, task list, BottomNavBarNew
    - Implement panel state management
    - Connect to TaskProvider for data
    - _Requirements: 1.1, 2.1, 3.1, 4.1_

  - [x] 11.2 Implement scrollable task list with hidden scrollbar

    - Configure ListView with hidden scrollbar
    - Ensure header and bottom nav remain fixed
    - Add slide-up animation for new tasks
    - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

  - [x] 11.3 Implement navigation between views

    - Handle bottom nav item taps
    - Switch between Home, Calendar, Documents, Profile views
    - _Requirements: 4.3, 4.4_

-

- [x] 12. Integrate with existing functionality

  - [x] 12.1 Connect task creation from slide-up panel

    - Wire panel submit to TaskProvider.createTask()
    - Close panel and refresh list on success
    - _Requirements: 5.8_

  - [x] 12.2 Connect task completion toggle

    - Wire circle button tap to TaskProvider.completeTask()
    - Update stats and progress on completion
    - _Requirements: 3.6, 2.6_

  - [x] 12.3 Connect task card tap to detail screen

    - Navigate to existing TaskDetailScreen on card tap
    - _Requirements: 9.2_

- [x] 13. Update main.dart to use new home screen

  - [x] 13.1 Replace HomeScreen with NewHomeScreen

    - Update main.dart to use NewHomeScreen as home
    - Ensure all providers are properly connected
    - _Requirements: All_

- [x] 14. Add interactive feedback and polish

  - [x] 14.1 Add hover/press effects to task cards

    - Implement shadow elevation on hover
    - Add press state feedback
    - _Requirements: 9.1, 9.4, 9.5_

  - [x] 14.2 Add entry animations for task cards

    - Implement slide-up animation for task list items
    - _Requirements: 8.5_

- [ ]\* 15. Write widget tests for new components

  - [ ]\* 15.1 Write widget tests for HeaderWidget
    - Test greeting displays correctly
    - Test avatar and menu button render
    - _Requirements: 1.1, 1.2, 1.3, 1.4_
  - [ ]\* 15.2 Write widget tests for StatsDashboard
    - Test four cards render with correct colors
    - Test counts display correctly
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_
  - [ ]\* 15.3 Write widget tests for TaskCardNew
    - Test card renders all elements
    - Test completed state styling
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_
  - [ ]\* 15.4 Write widget tests for CircularProgressWidget
    - Test progress ring renders
    - Test percentage text displays
    - _Requirements: 7.5_
  - [ ]\* 15.5 Write widget tests for SlideUpPanel
    - Test panel opens and closes
    - Test form elements render
    - _Requirements: 5.1, 5.6, 5.7_

- [x] 16. Final Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.
