// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todo_app/main.dart';
import 'package:todo_app/database/database_helper.dart';
import 'package:todo_app/repositories/task_repository.dart';
import 'package:todo_app/repositories/settings_repository.dart';
import 'package:todo_app/services/task_service.dart';
import 'package:todo_app/services/theme_service.dart';
import 'package:todo_app/services/notification_service.dart';

void main() {
  testWidgets('App initializes with providers', (WidgetTester tester) async {
    // Initialize SharedPreferences for testing
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    
    // Initialize dependencies
    final databaseHelper = DatabaseHelper();
    final taskRepository = TaskRepositoryImpl();
    final taskService = TaskServiceImpl(taskRepository);
    final themeService = ThemeServiceImpl(databaseHelper);
    final notificationService = NotificationService();
    final settingsRepository = SettingsRepositoryImpl(prefs);

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(
      taskService: taskService,
      themeService: themeService,
      notificationService: notificationService,
      settingsRepository: settingsRepository,
    ));

    // Verify that the app initializes
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
