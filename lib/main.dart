import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database/database_helper.dart';
import 'repositories/task_repository.dart';
import 'repositories/settings_repository.dart';
import 'services/task_service.dart';
import 'services/theme_service.dart';
import 'services/notification_service.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/new_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  final databaseHelper = DatabaseHelper();
  
  // Initialize database on first app launch
  // This ensures the database schema is created before any operations
  await databaseHelper.database;
  
  final taskRepository = TaskRepositoryImpl();
  final taskService = TaskServiceImpl(taskRepository);
  final themeService = ThemeServiceImpl(databaseHelper);
  final notificationService = NotificationService();
  
  // Initialize SharedPreferences for settings
  final prefs = await SharedPreferences.getInstance();
  final settingsRepository = SettingsRepositoryImpl(prefs);
  
  // Initialize notification service
  await notificationService.initialize();
  
  runApp(MyApp(
    taskService: taskService,
    themeService: themeService,
    notificationService: notificationService,
    settingsRepository: settingsRepository,
  ));
}

class MyApp extends StatefulWidget {
  final TaskService taskService;
  final ThemeService themeService;
  final NotificationService notificationService;
  final SettingsRepository settingsRepository;

  const MyApp({
    super.key,
    required this.taskService,
    required this.themeService,
    required this.notificationService,
    required this.settingsRepository,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  DateTime? _lastActiveDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lastActiveDate = DateTime.now();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  /// Handle app resume - restore state and refresh if date changed
  void _handleAppResumed() {
    final now = DateTime.now();
    
    // Check if date has changed since last active
    if (_lastActiveDate != null && !_isSameDay(_lastActiveDate!, now)) {
      // Date has changed, refresh today's tasks
      _refreshTasksOnDateChange();
    }
    
    _lastActiveDate = now;
  }

  /// Handle app pause - persist current state
  void _handleAppPaused() {
    // State is automatically persisted to SQLite database
    // No additional action needed as all operations are immediately persisted
    _lastActiveDate = DateTime.now();
  }

  /// Refresh tasks when date changes
  void _refreshTasksOnDateChange() {
    // Access the TaskProvider and reload tasks
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    taskProvider.loadTasks();
  }

  /// Check if two dates are on the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TaskProvider(widget.taskService, widget.notificationService)..loadTasks(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(widget.themeService)..loadTheme(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(widget.settingsRepository)..loadSettings(),
        ),
      ],
      child: Consumer2<ThemeProvider, SettingsProvider>(
        builder: (context, themeProvider, settingsProvider, child) {
          // Use settings provider theme mode if available, otherwise fall back to theme provider
          final themeMode = settingsProvider.isLoading 
              ? themeProvider.themeMode 
              : settingsProvider.themeMode;
          
          return MaterialApp(
            title: 'Todo App',
            theme: themeProvider.lightTheme,
            darkTheme: themeProvider.darkTheme,
            themeMode: themeMode,
            home: const NewHomeScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
