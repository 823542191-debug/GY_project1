import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/tasks/usage_monitor_service.dart';
import '../../data/datasources/local/care_local_data_source.dart';
import '../../data/datasources/remote/weather_api_client.dart';
import '../../data/repositories/care_repository_impl.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/repositories/care_repository.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../domain/usecases/calculate_period_reminder_date.dart';
import '../../domain/usecases/calculate_water_plan.dart';

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final careLocalDataSourceProvider = Provider<CareLocalDataSource>((ref) {
  return CareLocalDataSource(ref.watch(databaseProvider));
});

final careRepositoryProvider = Provider<CareRepository>((ref) {
  return CareRepositoryImpl(ref.watch(careLocalDataSourceProvider));
});

final weatherApiClientProvider = Provider<WeatherApiClient>((ref) {
  return WeatherApiClient();
});

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepositoryImpl(ref.watch(weatherApiClientProvider));
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

final usageMonitorServiceProvider = Provider<UsageMonitorService>((ref) {
  return UsageMonitorService();
});

final onboardingRequiredProvider = FutureProvider<bool>((ref) async {
  final repository = ref.watch(careRepositoryProvider);
  final profile = await repository.getUserProfile();
  final cycle = await repository.getMenstrualCycle();
  return profile == null || cycle == null;
});

final reminderBootstrapProvider = FutureProvider<void>((ref) async {
  final repository = ref.watch(careRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);
  final settings = await repository.getSettings();

  if (settings.waterReminderEnabled) {
    await notifications.scheduleDailyWaterReminders(
      CalculateWaterPlan.reminderTimes,
    );
  }

  if (settings.periodReminderEnabled) {
    final cycle = await repository.getMenstrualCycle();
    if (cycle != null) {
      await notifications.schedulePeriodReminders(
        CalculatePeriodReminderDate().nextStartAfterToday(
          cycle,
          DateTime.now(),
        ),
      );
    }
  }

  if (settings.lateNightReminderEnabled) {
    await notifications.scheduleLateNightReminder(
      hour: settings.lateNightHour,
      minute: settings.lateNightMinute,
    );
  }
});
