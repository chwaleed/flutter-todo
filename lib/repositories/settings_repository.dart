import 'package:shared_preferences/shared_preferences.dart';

/// Abstract interface for settings repository
abstract class SettingsRepository {
  /// Get all settings as a map
  Future<Map<String, dynamic>> getSettings();

  /// Save a single setting
  Future<void> saveSetting(String key, dynamic value);

  /// Delete a single setting
  Future<void> deleteSetting(String key);
}

/// Implementation of SettingsRepository using SharedPreferences
class SettingsRepositoryImpl implements SettingsRepository {
  final SharedPreferences _prefs;

  SettingsRepositoryImpl(this._prefs);

  @override
  Future<Map<String, dynamic>> getSettings() async {
    final Map<String, dynamic> settings = {};
    final keys = _prefs.getKeys();

    for (final key in keys) {
      final value = _prefs.get(key);
      if (value != null) {
        settings[key] = value;
      }
    }

    return settings;
  }

  @override
  Future<void> saveSetting(String key, dynamic value) async {
    if (value is String) {
      await _prefs.setString(key, value);
    } else if (value is int) {
      await _prefs.setInt(key, value);
    } else if (value is double) {
      await _prefs.setDouble(key, value);
    } else if (value is bool) {
      await _prefs.setBool(key, value);
    } else if (value is List<String>) {
      await _prefs.setStringList(key, value);
    } else {
      throw ArgumentError('Unsupported value type: ${value.runtimeType}');
    }
  }

  @override
  Future<void> deleteSetting(String key) async {
    await _prefs.remove(key);
  }
}
