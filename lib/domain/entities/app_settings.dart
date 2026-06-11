class AppSettings {
  const AppSettings({
    required this.id,
    required this.waterReminderEnabled,
    required this.periodReminderEnabled,
    required this.weatherReminderEnabled,
    required this.lateNightReminderEnabled,
    required this.lateNightHour,
    required this.lateNightMinute,
  });

  final int id;
  final bool waterReminderEnabled;
  final bool periodReminderEnabled;
  final bool weatherReminderEnabled;
  final bool lateNightReminderEnabled;
  final int lateNightHour;
  final int lateNightMinute;

  AppSettings copyWith({
    bool? waterReminderEnabled,
    bool? periodReminderEnabled,
    bool? weatherReminderEnabled,
    bool? lateNightReminderEnabled,
    int? lateNightHour,
    int? lateNightMinute,
  }) {
    return AppSettings(
      id: id,
      waterReminderEnabled: waterReminderEnabled ?? this.waterReminderEnabled,
      periodReminderEnabled:
          periodReminderEnabled ?? this.periodReminderEnabled,
      weatherReminderEnabled:
          weatherReminderEnabled ?? this.weatherReminderEnabled,
      lateNightReminderEnabled:
          lateNightReminderEnabled ?? this.lateNightReminderEnabled,
      lateNightHour: lateNightHour ?? this.lateNightHour,
      lateNightMinute: lateNightMinute ?? this.lateNightMinute,
    );
  }
}
