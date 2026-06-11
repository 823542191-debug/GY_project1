import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../data/datasources/local/care_local_data_source.dart';
import '../../data/datasources/remote/weather_api_client.dart';
import '../../data/repositories/care_repository_impl.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/app_settings.dart';
import '../database/app_database.dart';
import '../notifications/notification_service.dart';
import 'usage_monitor_service.dart';

const dailyCareCheckTask = 'daily_care_check_task';
const lateNightCheckTask = 'late_night_check_task';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    DartPluginRegistrant.ensureInitialized();
    WidgetsFlutterBinding.ensureInitialized();

    final notifications = NotificationService.instance;
    await notifications.initialize(requestPermission: false);
    final careRepository = CareRepositoryImpl(
      CareLocalDataSource(AppDatabase.instance),
    );

    try {
      final settings = await careRepository.getSettings();
      if (task == dailyCareCheckTask) {
        await _runDailyCareCheck(settings, careRepository, notifications);
      }
      if (task == lateNightCheckTask) {
        await _runLateNightCheck(settings, notifications);
      }
      return Future.value(true);
    } catch (_) {
      return Future.value(false);
    }
  });
}

class BackgroundTaskService {
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher);
    await registerTasks();
  }

  static Future<void> registerTasks() async {
    await Workmanager().registerPeriodicTask(
      dailyCareCheckTask,
      dailyCareCheckTask,
      frequency: const Duration(hours: 24),
      initialDelay: _delayUntilNext(hour: 20, minute: 0),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );

    await Workmanager().registerPeriodicTask(
      lateNightCheckTask,
      lateNightCheckTask,
      frequency: const Duration(minutes: 15),
      initialDelay: _delayUntilNext(hour: 23, minute: 30),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }

  static Duration _delayUntilNext({required int hour, required int minute}) {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, hour, minute);
    if (next.isBefore(now)) {
      next = next.add(const Duration(days: 1));
    }
    return next.difference(now);
  }
}

Future<void> _runDailyCareCheck(
  AppSettings settings,
  CareRepositoryImpl careRepository,
  NotificationService notifications,
) async {
  if (settings.periodReminderEnabled) {
    final cycle = await careRepository.getMenstrualCycle();
    if (cycle != null) {
      final days = cycle.daysUntilNextPeriod(DateTime.now());
      if (days == 3) {
        await notifications.showPeriodComing();
      }
      if (days == 0) {
        await notifications.showPeriodToday();
      }
    }
  }

  if (settings.weatherReminderEnabled) {
    final weatherRepository = WeatherRepositoryImpl(WeatherApiClient());
    final weather = await weatherRepository.getCurrentLocationWeather();
    if (weather.shouldBringUmbrella) {
      await notifications.showRainReminder();
    }
    if (weather.shouldAddClothes) {
      await notifications.showColdReminder();
    }
  }
}

Future<void> _runLateNightCheck(
  AppSettings settings,
  NotificationService notifications,
) async {
  if (!settings.lateNightReminderEnabled) {
    return;
  }

  final now = DateTime.now();
  final reminderTime = DateTime(
    now.year,
    now.month,
    now.day,
    settings.lateNightHour,
    settings.lateNightMinute,
  );
  final isLateWindow = now.isAfter(reminderTime) || now.hour < 5;
  if (!isLateWindow) {
    return;
  }

  final isActive = await UsageMonitorService().isActiveForLastThirtyMinutes();
  if (isActive) {
    await notifications.showLateNightReminder();
  }
}
