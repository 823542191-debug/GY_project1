import '../entities/app_settings.dart';
import '../entities/menstrual_cycle.dart';
import '../entities/period_record.dart';
import '../entities/user_profile.dart';
import '../entities/water_record.dart';

abstract class CareRepository {
  Future<UserProfile?> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);

  Future<MenstrualCycle?> getMenstrualCycle();
  Future<void> saveMenstrualCycle(MenstrualCycle cycle);
  Future<PeriodRecord?> getLatestPeriodRecord();
  Future<List<PeriodRecord>> getPeriodRecords({int limit = 12});
  Future<void> savePeriodRecord(PeriodRecord record);

  Future<List<WaterRecord>> getWaterRecords(DateTime start, DateTime end);
  Future<int> getWaterTotalForDay(DateTime day);
  Future<void> addWaterRecord(int amountMl, DateTime recordedAt);

  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
}
