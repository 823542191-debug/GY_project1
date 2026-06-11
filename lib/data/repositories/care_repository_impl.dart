import '../../domain/entities/app_settings.dart';
import '../../domain/entities/menstrual_cycle.dart';
import '../../domain/entities/period_record.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/water_record.dart';
import '../../domain/repositories/care_repository.dart';
import '../datasources/local/care_local_data_source.dart';
import '../models/app_settings_model.dart';
import '../models/menstrual_cycle_model.dart';
import '../models/period_record_model.dart';
import '../models/user_profile_model.dart';
import '../models/water_record_model.dart';

class CareRepositoryImpl implements CareRepository {
  CareRepositoryImpl(this._local);

  final CareLocalDataSource _local;

  @override
  Future<UserProfile?> getUserProfile() => _local.getUserProfile();

  @override
  Future<void> saveUserProfile(UserProfile profile) {
    return _local.saveUserProfile(UserProfileModel.fromEntity(profile));
  }

  @override
  Future<MenstrualCycle?> getMenstrualCycle() => _local.getMenstrualCycle();

  @override
  Future<void> saveMenstrualCycle(MenstrualCycle cycle) {
    return _local.saveMenstrualCycle(MenstrualCycleModel.fromEntity(cycle));
  }

  @override
  Future<PeriodRecord?> getLatestPeriodRecord() {
    return _local.getLatestPeriodRecord();
  }

  @override
  Future<List<PeriodRecord>> getPeriodRecords({int limit = 12}) {
    return _local.getPeriodRecords(limit: limit);
  }

  @override
  Future<void> savePeriodRecord(PeriodRecord record) {
    return _local.savePeriodRecord(PeriodRecordModel.fromEntity(record));
  }

  @override
  Future<List<WaterRecord>> getWaterRecords(DateTime start, DateTime end) {
    return _local.getWaterRecords(start, end);
  }

  @override
  Future<int> getWaterTotalForDay(DateTime day) {
    return _local.getWaterTotalForDay(day);
  }

  @override
  Future<void> addWaterRecord(int amountMl, DateTime recordedAt) {
    return _local.addWaterRecord(
      WaterRecordModel(amountMl: amountMl, recordedAt: recordedAt),
    );
  }

  @override
  Future<AppSettings> getSettings() => _local.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) {
    return _local.saveSettings(AppSettingsModel.fromEntity(settings));
  }
}
