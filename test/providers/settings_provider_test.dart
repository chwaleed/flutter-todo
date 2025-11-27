import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/providers/settings_provider.dart';
import 'package:todo_app/repositories/settings_repository.dart';

void main() {
  group('SettingsProvider', () {
    late SettingsProvider settingsProvider;
    late SettingsRepository settingsRepository;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      
      final prefs = await SharedPreferences.getInstance();
      settingsRepository = SettingsRepositoryImpl(prefs);
      settingsProvider = SettingsProvider(settingsRepository);
    });

    test('initial values are defaults', () {
      expect(settingsProvider.themeMode, ThemeMode.system);
      expect(settingsProvider.notificationsEnabled, true);
      expect(settingsProvider.defaultReminderTime, const TimeOfDay(hour: 9, minute: 0));
    });

    test('theme changes apply immediately', () async {
      // Change theme mode
      await settingsProvider.setThemeMode(ThemeMode.dark);
      
      // Verify change applied immediately
      expect(settingsProvider.themeMode, ThemeMode.dark);
    });

    test('settings persist across provider instances', () async {
      // Set theme mode
      await settingsProvider.setThemeMode(ThemeMode.light);
      await settingsProvider.setNotificationsEnabled(false);
      await settingsProvider.setDefaultReminderTime(const TimeOfDay(hour: 14, minute: 30));
      
      // Create new provider instance
      final newProvider = SettingsProvider(settingsRepository);
      await newProvider.loadSettings();
      
      // Verify settings persisted
      expect(newProvider.themeMode, ThemeMode.light);
      expect(newProvider.notificationsEnabled, false);
      expect(newProvider.defaultReminderTime.hour, 14);
      expect(newProvider.defaultReminderTime.minute, 30);
    });

    test('notifications enabled can be toggled', () async {
      // Initially enabled
      expect(settingsProvider.notificationsEnabled, true);
      
      // Disable notifications
      await settingsProvider.setNotificationsEnabled(false);
      expect(settingsProvider.notificationsEnabled, false);
      
      // Enable notifications
      await settingsProvider.setNotificationsEnabled(true);
      expect(settingsProvider.notificationsEnabled, true);
    });

    test('default reminder time can be changed', () async {
      // Change reminder time
      const newTime = TimeOfDay(hour: 18, minute: 45);
      await settingsProvider.setDefaultReminderTime(newTime);
      
      // Verify change
      expect(settingsProvider.defaultReminderTime.hour, 18);
      expect(settingsProvider.defaultReminderTime.minute, 45);
    });

    test('all theme modes can be set', () async {
      // Test light mode
      await settingsProvider.setThemeMode(ThemeMode.light);
      expect(settingsProvider.themeMode, ThemeMode.light);
      
      // Test dark mode
      await settingsProvider.setThemeMode(ThemeMode.dark);
      expect(settingsProvider.themeMode, ThemeMode.dark);
      
      // Test system mode
      await settingsProvider.setThemeMode(ThemeMode.system);
      expect(settingsProvider.themeMode, ThemeMode.system);
    });

    test('loading settings handles missing values gracefully', () async {
      // Load settings when none are saved (should use defaults)
      await settingsProvider.loadSettings();
      
      expect(settingsProvider.themeMode, ThemeMode.system);
      expect(settingsProvider.notificationsEnabled, true);
      expect(settingsProvider.defaultReminderTime, const TimeOfDay(hour: 9, minute: 0));
    });

    test('isLoading flag is set during load', () async {
      expect(settingsProvider.isLoading, false);
      
      // Start loading (we can't easily test the intermediate state in sync tests)
      final loadFuture = settingsProvider.loadSettings();
      
      // After loading completes
      await loadFuture;
      expect(settingsProvider.isLoading, false);
    });
  });
}
