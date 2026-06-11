import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../data/models/app_settings_model.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }

    final dbPath = await getDatabasesPath();
    final database = await openDatabase(
      p.join(dbPath, 'gy_love_assistant.db'),
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    _database = database;
    return database;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        gender TEXT NOT NULL,
        age INTEGER NOT NULL,
        height_cm REAL NOT NULL,
        weight_kg REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE menstrual_cycle (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        last_period_start TEXT NOT NULL,
        average_cycle_days INTEGER NOT NULL DEFAULT 28,
        period_length_days INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE water_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount_ml INTEGER NOT NULL,
        recorded_at TEXT NOT NULL
      )
    ''');

    await _createPeriodRecordsTable(db);

    await db.execute('''
      CREATE TABLE app_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        water_reminder_enabled INTEGER NOT NULL,
        period_reminder_enabled INTEGER NOT NULL,
        weather_reminder_enabled INTEGER NOT NULL,
        late_night_reminder_enabled INTEGER NOT NULL,
        late_night_hour INTEGER NOT NULL,
        late_night_minute INTEGER NOT NULL
      )
    ''');

    await db.insert(
      'app_settings',
      AppSettingsModel.defaults().toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createPeriodRecordsTable(db);
    }
  }

  Future<void> _createPeriodRecordsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS period_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        start_date TEXT NOT NULL,
        end_date TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
