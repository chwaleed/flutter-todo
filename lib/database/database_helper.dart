import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    
    try {
      _database = await _initDatabase();
      return _database!;
    } catch (e) {
      throw Exception('Failed to initialize database: $e');
    }
  }

  Future<Database> _initDatabase() async {
    try {
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'task_management.db');

      return await openDatabase(
        path,
        version: 2,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      throw Exception('Failed to open database: $e');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    try {
      // Create tasks table
      await db.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT,
          due_date INTEGER,
          due_time INTEGER,
          is_completed INTEGER NOT NULL DEFAULT 0,
          priority TEXT NOT NULL DEFAULT 'medium',
          repeat_type TEXT,
          repeat_days_of_week TEXT,
          repeat_end_date INTEGER,
          notification_id INTEGER,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''');

      // Create subtasks table
      await db.execute('''
        CREATE TABLE subtasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          task_id INTEGER NOT NULL,
          title TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0,
          order_index INTEGER NOT NULL,
          FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
        )
      ''');

      // Create settings table
      await db.execute('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');

      // Create indexes for performance optimization
      await db.execute('CREATE INDEX idx_tasks_due_date ON tasks(due_date)');
      await db.execute('CREATE INDEX idx_tasks_is_completed ON tasks(is_completed)');
      await db.execute('CREATE INDEX idx_tasks_repeat_type ON tasks(repeat_type)');
      await db.execute('CREATE INDEX idx_subtasks_task_id ON subtasks(task_id)');
    } catch (e) {
      throw Exception('Failed to create database schema: $e');
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
    // For future versions, add migration logic based on oldVersion and newVersion
    if (oldVersion < newVersion) {
      // Migration from version 1 to 2: Add priority column
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE tasks ADD COLUMN priority TEXT NOT NULL DEFAULT "medium"');
      }
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'task_management.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
