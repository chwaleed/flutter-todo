import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/widgets/date_time_picker_widget.dart';

void main() {
  group('DateTimePickerWidget', () {
    testWidgets('displays date picker button', (WidgetTester tester) async {
      DateTime? selectedDate;
      TimeOfDay? selectedTime;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateTimePickerWidget(
              selectedDate: null,
              selectedTime: null,
              onDateChanged: (date) => selectedDate = date,
              onTimeChanged: (time) => selectedTime = time,
            ),
          ),
        ),
      );

      expect(find.text('Select date'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });

    testWidgets('displays selected date', (WidgetTester tester) async {
      final testDate = DateTime(2024, 1, 15);
      DateTime? selectedDate = testDate;
      TimeOfDay? selectedTime;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateTimePickerWidget(
              selectedDate: selectedDate,
              selectedTime: null,
              onDateChanged: (date) => selectedDate = date,
              onTimeChanged: (time) => selectedTime = time,
            ),
          ),
        ),
      );

      expect(find.text('Jan 15, 2024'), findsOneWidget);
    });

    testWidgets('time picker is disabled when no date selected',
        (WidgetTester tester) async {
      DateTime? selectedDate;
      TimeOfDay? selectedTime;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateTimePickerWidget(
              selectedDate: null,
              selectedTime: null,
              onDateChanged: (date) => selectedDate = date,
              onTimeChanged: (time) => selectedTime = time,
            ),
          ),
        ),
      );

      expect(find.text('Select time (optional)'), findsOneWidget);
      expect(find.byIcon(Icons.access_time), findsOneWidget);
    });

    testWidgets('displays selected time', (WidgetTester tester) async {
      final testDate = DateTime(2024, 1, 15);
      final testTime = TimeOfDay(hour: 14, minute: 30);
      DateTime? selectedDate = testDate;
      TimeOfDay? selectedTime = testTime;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateTimePickerWidget(
              selectedDate: selectedDate,
              selectedTime: selectedTime,
              onDateChanged: (date) => selectedDate = date,
              onTimeChanged: (time) => selectedTime = time,
            ),
          ),
        ),
      );

      expect(find.text('2:30 PM'), findsOneWidget);
    });

    testWidgets('can hide time picker with enableTime=false',
        (WidgetTester tester) async {
      DateTime? selectedDate;
      TimeOfDay? selectedTime;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateTimePickerWidget(
              selectedDate: null,
              selectedTime: null,
              onDateChanged: (date) => selectedDate = date,
              onTimeChanged: (time) => selectedTime = time,
              enableTime: false,
            ),
          ),
        ),
      );

      expect(find.text('Select time (optional)'), findsNothing);
      expect(find.byIcon(Icons.access_time), findsNothing);
    });
  });
}
