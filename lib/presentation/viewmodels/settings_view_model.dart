import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/care_repository.dart';
import '../../domain/usecases/calculate_period_reminder_date.dart';
import '../../domain/usecases/calculate_water_plan.dart';
import '../providers/app_providers.dart';

class SettingsViewModel extends StateNotifier<AsyncValue<AppSettings>> {
  SettingsViewModel(this._repository, this._ref)
      : super(const AsyncValue.loading()) {
    load();
  }

  final CareRepository _repository;
  final Ref _ref;

  Future<void> load() async {
    state = AsyncValue.data(await _repository.getSettings());
  }

  Future<void> save(AppSettings settings) async {
    await _repository.saveSettings(settings);
    state = AsyncValue.data(settings);

    final notifications = _ref.read(notificationServiceProvider);
    if (settings.waterReminderEnabled) {
      await notifications.scheduleDailyWaterReminders(
        CalculateWaterPlan.reminderTimes,
      );
    } else {
      await notifications.cancelWaterReminders();
    }

    if (settings.periodReminderEnabled) {
      final cycle = await _repository.getMenstrualCycle();
      if (cycle != null) {
        await notifications.schedulePeriodReminders(
          CalculatePeriodReminderDate().nextStartAfterToday(
            cycle,
            DateTime.now(),
          ),
        );
      }
    } else {
      await notifications.cancelPeriodReminders();
    }

    if (settings.lateNightReminderEnabled) {
      await notifications.scheduleLateNightReminder(
        hour: settings.lateNightHour,
        minute: settings.lateNightMinute,
      );
    } else {
      await notifications.cancelLateNightReminder();
    }
  }
}

final settingsViewModelProvider =
    StateNotifierProvider<SettingsViewModel, AsyncValue<AppSettings>>((ref) {
  return SettingsViewModel(ref.watch(careRepositoryProvider), ref);
});
