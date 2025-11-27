import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../services/export_service.dart';
import '../repositories/task_repository.dart';

/// Settings screen for app configuration
/// Provides sections for Appearance, Notifications, Data, and About
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _buildAppearanceSection(context),
          const Divider(height: 32),
          _buildNotificationsSection(context),
          const Divider(height: 32),
          _buildDataSection(context),
          const Divider(height: 32),
          _buildAboutSection(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Build Appearance section
  Widget _buildAppearanceSection(BuildContext context) {
    return SettingsSection(
      title: 'Appearance',
      children: [
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SettingsTile(
              title: 'Theme Mode',
              subtitle: _getThemeModeLabel(settingsProvider.themeMode),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showThemeModeDialog(context, settingsProvider),
            );
          },
        ),
      ],
    );
  }

  /// Build Notifications section
  Widget _buildNotificationsSection(BuildContext context) {
    return SettingsSection(
      title: 'Notifications',
      children: [
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SettingsTile(
              title: 'Enable Notifications',
              subtitle: 'Receive reminders for your tasks',
              trailing: Switch(
                value: settingsProvider.notificationsEnabled,
                onChanged: (value) {
                  settingsProvider.setNotificationsEnabled(value);
                },
              ),
            );
          },
        ),
        Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SettingsTile(
              title: 'Default Reminder Time',
              subtitle: _formatTimeOfDay(settingsProvider.defaultReminderTime),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showReminderTimePicker(context, settingsProvider),
            );
          },
        ),
      ],
    );
  }

  /// Build Data section
  Widget _buildDataSection(BuildContext context) {
    return SettingsSection(
      title: 'Data',
      children: [
        SettingsTile(
          title: 'Export Tasks (CSV)',
          subtitle: 'Export all tasks to CSV file',
          trailing: const Icon(Icons.file_download),
          onTap: () => _exportTasksCSV(context),
        ),
        SettingsTile(
          title: 'Export Tasks (PDF)',
          subtitle: 'Export all tasks to PDF file',
          trailing: const Icon(Icons.picture_as_pdf),
          onTap: () => _exportTasksPDF(context),
        ),
        SettingsTile(
          title: 'Clear Completed Tasks',
          subtitle: 'Remove all completed tasks',
          trailing: const Icon(Icons.delete_sweep),
          onTap: () => _showClearCompletedDialog(context),
        ),
      ],
    );
  }

  /// Build About section
  Widget _buildAboutSection(BuildContext context) {
    return SettingsSection(
      title: 'About',
      children: [
        const SettingsTile(
          title: 'App Version',
          subtitle: '1.0.0',
        ),
        SettingsTile(
          title: 'Privacy Policy',
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _showInfoDialog(
            context,
            'Privacy Policy',
            'Your privacy is important to us. All data is stored locally on your device.',
          ),
        ),
        SettingsTile(
          title: 'Terms of Service',
          trailing: const Icon(Icons.open_in_new),
          onTap: () => _showInfoDialog(
            context,
            'Terms of Service',
            'By using this app, you agree to use it responsibly and in accordance with applicable laws.',
          ),
        ),
      ],
    );
  }

  /// Show theme mode selection dialog
  void _showThemeModeDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme Mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Light'),
              leading: Radio<ThemeMode>(
                value: ThemeMode.light,
                groupValue: provider.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    provider.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              onTap: () {
                provider.setThemeMode(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Dark'),
              leading: Radio<ThemeMode>(
                value: ThemeMode.dark,
                groupValue: provider.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    provider.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              onTap: () {
                provider.setThemeMode(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('System'),
              leading: Radio<ThemeMode>(
                value: ThemeMode.system,
                groupValue: provider.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    provider.setThemeMode(value);
                    Navigator.pop(context);
                  }
                },
              ),
              onTap: () {
                provider.setThemeMode(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Show reminder time picker
  Future<void> _showReminderTimePicker(
    BuildContext context,
    SettingsProvider provider,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: provider.defaultReminderTime,
    );

    if (picked != null) {
      provider.setDefaultReminderTime(picked);
    }
  }

  /// Export tasks to CSV
  Future<void> _exportTasksCSV(BuildContext context) async {
    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final exportService = ExportServiceImpl(TaskRepositoryImpl());
      
      final filePath = await exportService.exportToCSV(taskProvider.allTasks);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tasks exported to:\n$filePath'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Export tasks to PDF
  Future<void> _exportTasksPDF(BuildContext context) async {
    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final exportService = ExportServiceImpl(TaskRepositoryImpl());
      
      final filePath = await exportService.exportToPDF(taskProvider.allTasks);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tasks exported to:\n$filePath'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Show clear completed tasks confirmation dialog
  void _showClearCompletedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Completed Tasks'),
        content: const Text(
          'Are you sure you want to delete all completed tasks? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _clearCompletedTasks(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// Clear all completed tasks
  Future<void> _clearCompletedTasks(BuildContext context) async {
    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      final completedTasks = taskProvider.allTasks.where((t) => t.isCompleted).toList();
      
      for (final task in completedTasks) {
        if (task.id != null) {
          await taskProvider.deleteTask(task.id!);
        }
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${completedTasks.length} completed tasks deleted'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to clear tasks: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Show info dialog
  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Get theme mode label
  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  /// Format TimeOfDay to string
  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

/// Settings section widget
class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
        ...children,
      ],
    );
  }
}

/// Settings tile widget
class SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing,
      onTap: onTap,
      enabled: onTap != null,
    );
  }
}
