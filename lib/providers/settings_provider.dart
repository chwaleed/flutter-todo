import 'package:flutter/material.dart';
import '../repositories/settings_repository.dart';

/// Provider for managing app settings state
/// Handles settings persistence and updates
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;

  // Settings keys
  static const String _themeModeKey = 'theme_mode';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _defaultReminderHourKey = 'default_reminder_hour';
  static const String _defaultReminderMinuteKey = 'default_reminder_minute';

  // Settings state
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  TimeOfDay _defaultReminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isLoading = false;

  SettingsProvider(this._repository);

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  TimeOfDay get defaultReminderTime => _defaultReminderTime;
  bool get isLoading => _isLoading;

  /// Load all settings from repository
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final settings = await _repository.getSettings();

      // Load theme mode
      final themeModeString = settings[_themeModeKey] as String?;
      if (themeModeString != null) {
        _themeMode = _parseThemeMode(themeModeString);
      }

      // Load notifications enabled
      final notificationsEnabledValue = settings[_notificationsEnabledKey] as bool?;
      if (notificationsEnabledValue != null) {
        _notificationsEnabled = notificationsEnabledValue;
      }

      // Load default reminder time
      final reminderHour = settings[_defaultReminderHourKey] as int?;
      final reminderMinute = settings[_defaultReminderMinuteKey] as int?;
      if (reminderHour != null && reminderMinute != null) {
        _defaultReminderTime = TimeOfDay(hour: reminderHour, minute: reminderMinute);
      }
    } catch (e) {
      // Use default values if loading fails
      _themeMode = ThemeMode.system;
      _notificationsEnabled = true;
      _defaultReminderTime = const TimeOfDay(hour: 9, minute: 0);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Set and persist theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    notifyListeners();

    try {
      await _repository.saveSetting(_themeModeKey, _themeModeToString(mode));
    } catch (e) {
      // Revert on error
      await loadSettings();
    }
  }

  /// Set and persist notifications enabled
  Future<void> setNotificationsEnabled(bool enabled) async {
    if (_notificationsEnabled == enabled) return;

    _notificationsEnabled = enabled;
    notifyListeners();

    try {
      await _repository.saveSetting(_notificationsEnabledKey, enabled);
    } catch (e) {
      // Revert on error
      await loadSettings();
    }
  }

  /// Set and persist default reminder time
  Future<void> setDefaultReminderTime(TimeOfDay time) async {
    if (_defaultReminderTime == time) return;

    _defaultReminderTime = time;
    notifyListeners();

    try {
      await _repository.saveSetting(_defaultReminderHourKey, time.hour);
      await _repository.saveSetting(_defaultReminderMinuteKey, time.minute);
    } catch (e) {
      // Revert on error
      await loadSettings();
    }
  }

  /// Convert ThemeMode to string for storage
  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  /// Parse ThemeMode from string
  ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
