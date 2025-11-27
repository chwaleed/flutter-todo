import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/widgets/enhanced_slide_up_panel.dart';
import 'package:todo_app/models/task_creation_data.dart';

void main() {
  group('EnhancedSlideUpPanel', () {
    testWidgets('should render key elements when open', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EnhancedSlideUpPanel(
              isOpen: true,
              onClose: () {},
              onSubmit: (data) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should show the panel title
      expect(find.text('Create New Task'), findsOneWidget);
      
      // Should show title input field
      expect(find.text('Title *'), findsOneWidget);
      
      // Should show description field
      expect(find.text('Description'), findsOneWidget);
    });

    testWidgets('should not render when closed', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EnhancedSlideUpPanel(
              isOpen: false,
              onClose: () {},
              onSubmit: (data) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Should not show the panel
      expect(find.text('Create New Task'), findsNothing);
    });

    testWidgets('should validate and show error for empty title', (WidgetTester tester) async {
      TaskCreationData? submittedData;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EnhancedSlideUpPanel(
              isOpen: true,
              onClose: () {},
              onSubmit: (data) {
                submittedData = data;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap submit button using scrolling
      await tester.dragUntilVisible(
        find.text('Create Task'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      
      await tester.tap(find.text('Create Task'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // Should show error message
      expect(find.text('Task title is required'), findsOneWidget);
      
      // Should not have submitted
      expect(submittedData, isNull);
    });

    testWidgets('should accept valid task input', (WidgetTester tester) async {
      TaskCreationData? submittedData;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EnhancedSlideUpPanel(
              isOpen: true,
              onClose: () {},
              onSubmit: (data) {
                submittedData = data;
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Enter title
      await tester.enterText(
        find.widgetWithText(TextField, 'What do you need to do?'),
        'Test Task',
      );

      await tester.pumpAndSettle();

      // Scroll to submit button and tap
      await tester.dragUntilVisible(
        find.text('Create Task'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );
      
      await tester.tap(find.text('Create Task'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // Should have submitted data
      expect(submittedData, isNotNull);
      expect(submittedData!.title, 'Test Task');
    });
  });
}
