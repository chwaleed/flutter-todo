import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/models/subtask.dart';
import 'package:todo_app/widgets/subtask_manager_widget.dart';

void main() {
  group('SubtaskManagerWidget', () {
    testWidgets('displays subtask header', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: const [],
              onAdd: (_) async {},
              onToggle: (_) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      expect(find.text('Subtasks'), findsOneWidget);
    });

    testWidgets('displays add subtask input field', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: const [],
              onAdd: (_) async {},
              onToggle: (_) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Add a subtask'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('displays subtask list', (WidgetTester tester) async {
      final subtasks = [
        const Subtask(
          id: 1,
          taskId: 1,
          title: 'Subtask 1',
          isCompleted: false,
          order: 0,
        ),
        const Subtask(
          id: 2,
          taskId: 1,
          title: 'Subtask 2',
          isCompleted: true,
          order: 1,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: subtasks,
              onAdd: (_) async {},
              onToggle: (_) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      expect(find.text('Subtask 1'), findsOneWidget);
      expect(find.text('Subtask 2'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
    });

    testWidgets('displays completion percentage', (WidgetTester tester) async {
      final subtasks = [
        const Subtask(
          id: 1,
          taskId: 1,
          title: 'Subtask 1',
          isCompleted: true,
          order: 0,
        ),
        const Subtask(
          id: 2,
          taskId: 1,
          title: 'Subtask 2',
          isCompleted: false,
          order: 1,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: subtasks,
              onAdd: (_) async {},
              onToggle: (_) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
    });

    testWidgets('calls onAdd when add button is pressed',
        (WidgetTester tester) async {
      String? addedTitle;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: const [],
              onAdd: (title) async {
                addedTitle = title;
              },
              onToggle: (_) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'New subtask');
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(addedTitle, 'New subtask');
    });

    testWidgets('shows error when adding empty subtask',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: const [],
              onAdd: (_) async {},
              onToggle: (_) async {},
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Subtask title cannot be empty'), findsOneWidget);
    });

    testWidgets('calls onToggle when checkbox is tapped',
        (WidgetTester tester) async {
      Subtask? toggledSubtask;
      final subtask = const Subtask(
        id: 1,
        taskId: 1,
        title: 'Test subtask',
        isCompleted: false,
        order: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubtaskManagerWidget(
              taskId: 1,
              subtasks: [subtask],
              onAdd: (_) async {},
              onToggle: (s) async {
                toggledSubtask = s;
              },
              onDelete: (_) async {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(toggledSubtask, subtask);
    });
  });
}
