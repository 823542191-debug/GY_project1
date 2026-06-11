import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_utils.dart';
import '../../models/app_settings_model.dart';
import '../../models/menstrual_cycle_model.dart';
import '../../models/period_record_model.dart';
import '../../models/user_profile_model.dart';
import '../../models/water_record_model.dart';

class CareLocalDataSource {
  CareLocalDataSource(this._database);

  final AppDatabase _database;

  Future<Database> get _db => _database.database;

  Future<UserProfileModel?> getUserProfile() async {
    final rows = await (await _db).query('user_profile', limit: 1);
    if (rows.isEmpty) {
      return null;
    }
    return UserProfileModel.fromMap(rows.first);
  }

  Future<void> saveUserProfile(UserProfileModel profile) async {
    await (await _db).insert(
      'user_profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<MenstrualCycleModel?> getMenstrualCycle() async {
    final rows = await (await _db).query('menstrual_cycle', limit: 1);
    if (rows.isEmpty) {
      return null;
    }
    return MenstrualCycleModel.fromMap(rows.first);
  }

  Future<void> saveMenstrualCycle(MenstrualCycleModel cycle) async {
    await (await _db).insert(
      'menstrual_cycle',
      cycle.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<PeriodRecordModel?> getLatestPeriodRecord() async {
    final rows = await (await _db).query(
      'period_records',
      orderBy: 'start_date DESC',
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return PeriodRecordModel.fromMap(rows.first);
  }

  Future<List<PeriodRecordModel>> getPeriodRecords({int limit = 12}) async {
    final rows = await (await _db).query(
      'period_records',
      orderBy: 'start_date DESC',
      limit: limit,
    );
    return rows.map(PeriodRecordModel.fromMap).toList();
  }

  Future<void> savePeriodRecord(PeriodRecordModel record) async {
    final db = await _db;
    if (record.id == null) {
      await db.insert('period_records', record.toMap());
      return;
    }
    await db.update(
      'period_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: <int>[record.id!],
    );
  }

  Future<List<WaterRecordModel>> getWaterRecords(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await (await _db).query(
      'water_records',
      where: 'recorded_at BETWEEN ? AND ?',
      whereArgs: <String>[start.toIso8601String(), end.toIso8601String()],
      orderBy: 'recorded_at DESC',
    );
    return rows.map(WaterRecordModel.fromMap).toList();
  }

  Future<int> getWaterTotalForDay(DateTime day) async {
    final rows = await (await _db).rawQuery(
      '''
      SELECT COALESCE(SUM(amount_ml), 0) AS total
      FROM water_records
      WHERE recorded_at BETWEEN ? AND ?
      ''',
      <String>[
        AppDateUtils.startOfDay(day).toIso8601String(),
        AppDateUtils.endOfDay(day).toIso8601String(),
      ],
    );
    return (rows.first['total'] as int?) ?? 0;
  }

  Future<void> addWaterRecord(WaterRecordModel record) async {
    await (await _db).insert('water_records', record.toMap());
  }

  Future<AppSettingsModel> getSettings() async {
    final rows = await (await _db).query('app_settings', limit: 1);
    if (rows.isEmpty) {
      final defaults = AppSettingsModel.defaults();
      await saveSettings(defaults);
      return defaults;
    }
    return AppSettingsModel.fromMap(rows.first);
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    await (await _db).insert(
      'app_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
