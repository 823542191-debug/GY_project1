import '../../domain/entities/app_settings.dart';

class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    required super.id,
    required super.waterReminderEnabled,
    required super.periodReminderEnabled,
    required super.weatherReminderEnabled,
    required super.lateNightReminderEnabled,
    required super.lateNightHour,
    required super.lateNightMinute,
  });

  factory AppSettingsModel.defaults() {
    return const AppSettingsModel(
      id: 1,
      waterReminderEnabled: true,
      periodReminderEnabled: true,
      weatherReminderEnabled: true,
      lateNightReminderEnabled: true,
      lateNightHour: 23,
      lateNightMinute: 30,
    );
  }

  factory AppSettingsModel.fromMap(Map<String, Object?> map) {
    return AppSettingsModel(
      id: map['id'] as int,
      waterReminderEnabled: map['water_reminder_enabled'] == 1,
      periodReminderEnabled: map['period_reminder_enabled'] == 1,
      weatherReminderEnabled: map['weather_reminder_enabled'] == 1,
      lateNightReminderEnabled: map['late_night_reminder_enabled'] == 1,
      lateNightHour: map['late_night_hour'] as int,
      lateNightMinute: map['late_night_minute'] as int,
    );
  }

  factory AppSettingsModel.fromEntity(AppSettings settings) {
    return AppSettingsModel(
      id: settings.id,
      waterReminderEnabled: settings.waterReminderEnabled,
      periodReminderEnabled: settings.periodReminderEnabled,
      weatherReminderEnabled: settings.weatherReminderEnabled,
      lateNightReminderEnabled: settings.lateNightReminderEnabled,
      lateNightHour: settings.lateNightHour,
      lateNightMinute: settings.lateNightMinute,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'water_reminder_enabled': waterReminderEnabled ? 1 : 0,
      'period_reminder_enabled': periodReminderEnabled ? 1 : 0,
      'weather_reminder_enabled': weatherReminderEnabled ? 1 : 0,
      'late_night_reminder_enabled': lateNightReminderEnabled ? 1 : 0,
      'late_night_hour': lateNightHour,
      'late_night_minute': lateNightMinute,
    };
  }
}
