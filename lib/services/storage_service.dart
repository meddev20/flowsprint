import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';

class StorageService {
  static Database? _database;
  static SharedPreferences? _prefs;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'focus_flow_v2.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Migration logic if needed, but since we changed db name for fresh start, onCreate handles it
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        isCompleted INTEGER,
        createdAt TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER,
        taskName TEXT,
        durationSeconds INTEGER,
        timestamp TEXT,
        type TEXT,
        tag TEXT,
        note TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        icon TEXT,
        isUnlocked INTEGER,
        unlockedAt TEXT
      )
    ''');
    
    // Initial achievements
    await _insertInitialAchievements(db);
  }

  Future<void> _insertInitialAchievements(Database db) async {
    List<Achievement> initial = [
      Achievement(id: 'first_session', title: 'First Steps', description: 'Complete your first focus session', icon: '🎯'),
      Achievement(id: 'ten_sessions', title: 'Deep Worker', description: 'Complete 10 focus sessions', icon: '🔥'),
      Achievement(id: 'fifty_hours', title: 'Master', description: 'Focus for 50 total hours', icon: '👑'),
      Achievement(id: 'streak_7', title: 'Consistency', description: 'Maintain a 7-day focus streak', icon: '💎'),
    ];
    for (var a in initial) {
      await db.insert('achievements', a.toMap());
    }
  }

  // Task Operations
  Future<int> addTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tasks', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  Future<void> updateTask(Task task) async {
    final db = await database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Session Operations
  Future<int> addSession(FocusSession session) async {
    final db = await database;
    return await db.insert('sessions', session.toMap());
  }

  Future<List<FocusSession>> getSessions() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('sessions', orderBy: 'timestamp DESC');
    return List.generate(maps.length, (i) => FocusSession.fromMap(maps[i]));
  }

  Future<void> updateSessionNote(int id, String note) async {
    final db = await database;
    await db.update('sessions', {'note': note}, where: 'id = ?', whereArgs: [id]);
  }

  // Achievement Operations
  Future<List<Achievement>> getAchievements() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('achievements');
    return List.generate(maps.length, (i) => Achievement.fromMap(maps[i]));
  }

  Future<void> unlockAchievement(String id) async {
    final db = await database;
    await db.update(
      'achievements', 
      {'isUnlocked': 1, 'unlockedAt': DateTime.now().toIso8601String()},
      where: 'id = ?', 
      whereArgs: [id]
    );
  }

  // Settings Operations
  Future<AppSettings> loadSettings() async {
    _prefs ??= await SharedPreferences.getInstance();
    return AppSettings(
      focusDuration: _prefs!.getInt('focusDuration') ?? 25,
      shortBreakDuration: _prefs!.getInt('shortBreakDuration') ?? 5,
      longBreakDuration: _prefs!.getInt('longBreakDuration') ?? 15,
      sessionsUntilLongBreak: _prefs!.getInt('sessionsUntilLongBreak') ?? 4,
      isDarkMode: _prefs!.getBool('isDarkMode') ?? false,
      accentColor: Color(_prefs!.getInt('accentColor') ?? Colors.blue.value),
      soundEnabled: _prefs!.getBool('soundEnabled') ?? true,
      deepFocusMode: _prefs!.getBool('deepFocusMode') ?? false,
      dailyGoalSessions: _prefs!.getInt('dailyGoalSessions') ?? 4,
      onboardingCompleted: _prefs!.getBool('onboardingCompleted') ?? false,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setInt('focusDuration', settings.focusDuration);
    await _prefs!.setInt('shortBreakDuration', settings.shortBreakDuration);
    await _prefs!.setInt('longBreakDuration', settings.longBreakDuration);
    await _prefs!.setInt('sessionsUntilLongBreak', settings.sessionsUntilLongBreak);
    await _prefs!.setBool('isDarkMode', settings.isDarkMode);
    await _prefs!.setInt('accentColor', settings.accentColor.value);
    await _prefs!.setBool('soundEnabled', settings.soundEnabled);
    await _prefs!.setBool('deepFocusMode', settings.deepFocusMode);
    await _prefs!.setInt('dailyGoalSessions', settings.dailyGoalSessions);
    await _prefs!.setBool('onboardingCompleted', settings.onboardingCompleted);
  }
}
