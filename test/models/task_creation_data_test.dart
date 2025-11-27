import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/models/task_creation_data.dart';
import 'package:todo_app/models/task.dart';

void main() {
  group('TaskCreationData', () {
    test('should create with default values', () {
      final data = TaskCreationData(title: 'Test Task');
      
      expect(data.title, 'Test Task');
      expect(data.description, '');
      expect(data.dueDate, null);
      expect(data.dueTime, null);
      expect(data.priority, TaskPriority.medium);
      expect(data.category, 'Other');
    });

    test('should create with all values', () {
      final dueDate = DateTime(2024, 12, 31);
      final dueTime = TimeOfDay(hour: 14, minute: 30);
      
      final data = TaskCreationData(
        title: 'Test Task',
        description: 'Test Description',
        dueDate: dueDate,
        dueTime: dueTime,
        priority: TaskPriority.high,
        category: 'Work',
      );
      
      expect(data.title, 'Test Task');
      expect(data.description, 'Test Description');
      expect(data.dueDate, dueDate);
      expect(data.dueTime, dueTime);
      expect(data.priority, TaskPriority.high);
      expect(data.category, 'Work');
    });

    test('should validate successfully with valid title', () {
      final data = TaskCreationData(title: 'Valid Title');
      final result = data.validate();
      
      expect(result.isValid, true);
      expect(result.errorMessage, null);
    });

    test('should fail validation with empty title', () {
      final data = TaskCreationData(title: '');
      final result = data.validate();
      
      expect(result.isValid, false);
      expect(result.errorMessage, isNotNull);
    });

    test('should fail validation with whitespace-only title', () {
      final data = TaskCreationData(title: '   ');
      final result = data.validate();
      
      expect(result.isValid, false);
      expect(result.errorMessage, isNotNull);
    });

    test('should convert to Task correctly', () {
      final dueDate = DateTime(2024, 12, 31);
      final dueTime = TimeOfDay(hour: 14, minute: 30);
      
      final data = TaskCreationData(
        title: 'Test Task',
        description: 'Test Description',
        dueDate: dueDate,
        dueTime: dueTime,
        priority: TaskPriority.high,
        category: 'Work',
      );
      
      final task = data.toTask();
      
      expect(task.title, 'Test Task');
      expect(task.description, 'Test Description');
      expect(task.dueDate, dueDate);
      expect(task.priority, TaskPriority.high);
      expect(task.dueTime, isNotNull);
      expect(task.dueTime!.hour, 14);
      expect(task.dueTime!.minute, 30);
    });

    test('should handle null description when converting to Task', () {
      final data = TaskCreationData(
        title: 'Test Task',
        description: '',
      );
      
      final task = data.toTask();
      
      expect(task.description, null);
    });

    test('should handle null dueTime when converting to Task', () {
      final dueDate = DateTime(2024, 12, 31);
      
      final data = TaskCreationData(
        title: 'Test Task',
        dueDate: dueDate,
        dueTime: null,
      );
      
      final task = data.toTask();
      
      expect(task.dueDate, dueDate);
      expect(task.dueTime, null);
    });

    test('should create copy with updated values', () {
      final data = TaskCreationData(
        title: 'Original',
        priority: TaskPriority.low,
      );
      
      final updated = data.copyWith(
        title: 'Updated',
        priority: TaskPriority.high,
      );
      
      expect(updated.title, 'Updated');
      expect(updated.priority, TaskPriority.high);
      expect(data.title, 'Original'); // Original unchanged
    });
  });
}
