import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/task_history.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'task_manager.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add deadline column to existing tasks table
      await db.execute('ALTER TABLE tasks ADD COLUMN deadline TEXT NOT NULL DEFAULT ""');
      
      // Update existing tasks with default deadlines
      final tasks = await db.query('tasks');
      for (final task in tasks) {
        final category = task['category'] as String;
        final createdAt = DateTime.parse(task['created_at'] as String);
        final deadline = _getDefaultDeadlineForCategory(category, createdAt);
        await db.update(
          'tasks',
          {'deadline': deadline.toIso8601String()},
          where: 'id = ?',
          whereArgs: [task['id']],
        );
      }
    }
    
    if (oldVersion < 3) {
      // Add reminder_minutes column
      await db.execute('ALTER TABLE tasks ADD COLUMN reminder_minutes TEXT DEFAULT "60,30,15,5"');
    }
  }

  DateTime _getDefaultDeadlineForCategory(String category, DateTime baseDate) {
    switch (category) {
      case 'daily':
      case 'standard':
        return DateTime(baseDate.year, baseDate.month, baseDate.day, 23, 59, 59);
      case 'weekly':
        final daysUntilSunday = 7 - baseDate.weekday;
        final endOfWeek = baseDate.add(Duration(days: daysUntilSunday));
        return DateTime(endOfWeek.year, endOfWeek.month, endOfWeek.day, 23, 59, 59);
      case 'monthly':
        final lastDayOfMonth = DateTime(baseDate.year, baseDate.month + 1, 0);
        return DateTime(lastDayOfMonth.year, lastDayOfMonth.month, lastDayOfMonth.day, 23, 59, 59);
      default:
        return DateTime(baseDate.year, baseDate.month, baseDate.day, 23, 59, 59);
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT NOT NULL,
        completion_percentage INTEGER DEFAULT 0,
        is_completed INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deadline TEXT NOT NULL,
        reminder_minutes TEXT DEFAULT "60,30,15,5"
      )
    ''');

    await db.execute('''
      CREATE TABLE task_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        completion_percentage INTEGER DEFAULT 0,
        is_completed INTEGER DEFAULT 0,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE,
        UNIQUE(task_id, date)
      )
    ''');
  }

  // Task CRUD operations
  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<List<Task>> getTasksByCategory(String category) async {
    final db = await database;
    List<Map<String, dynamic>> maps;
    
    if (category == 'daily') {
      // For daily tab, get both daily and standard tasks
      maps = await db.query(
        'tasks',
        where: 'category IN (?, ?)',
        whereArgs: ['daily', 'standard'],
        orderBy: 'deadline ASC',
      );
    } else {
      maps = await db.query(
        'tasks',
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'deadline ASC',
      );
    }
    
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Task History operations
  Future<void> insertOrUpdateTaskHistory(TaskHistory history) async {
    final db = await database;
    await db.insert(
      'task_history',
      history.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TaskHistory>> getTaskHistoryByDate(String date) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'task_history',
      where: 'date = ?',
      whereArgs: [date],
    );
    return List.generate(maps.length, (i) => TaskHistory.fromMap(maps[i]));
  }

  Future<List<TaskHistory>> getTaskHistoryByTaskId(int taskId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'task_history',
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => TaskHistory.fromMap(maps[i]));
  }

  Future<List<Map<String, dynamic>>> getAllTaskHistory() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT th.*, t.title, t.category 
      FROM task_history th 
      JOIN tasks t ON th.task_id = t.id 
      ORDER BY th.date DESC, t.title
    ''');
  }
}