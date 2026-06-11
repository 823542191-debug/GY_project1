import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../core/utils/date_utils.dart';
import '../../domain/entities/menstrual_cycle.dart';
import '../../domain/entities/period_record.dart';
import '../../domain/repositories/care_repository.dart';
import '../../domain/usecases/calculate_period_reminder_date.dart';
import '../providers/app_providers.dart';
import 'home_view_model.dart';

class PeriodViewModel extends StateNotifier<AsyncValue<void>> {
  PeriodViewModel(this._repository, this._notifications, this._ref)
      : super(const AsyncValue.data(null));

  final CareRepository _repository;
  final NotificationService _notifications;
  final Ref _ref;

  Future<void> recordStart(DateTime startDate) async {
    state = const AsyncValue.loading();
    try {
      final start = AppDateUtils.startOfDay(startDate);
      await _repository.savePeriodRecord(
        PeriodRecord(
          startDate: start,
          createdAt: DateTime.now(),
        ),
      );
      await _saveCycleFromPeriod(start: start, lengthDays: 7);
      await _reschedulePeriodReminder();
      _refreshProviders();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> recordEnd(DateTime endDate) async {
    state = const AsyncValue.loading();
    try {
      final latest = await _repository.getLatestPeriodRecord();
      if (latest == null) {
        throw Exception('请先记录生理期开始日期');
      }
      final end = AppDateUtils.startOfDay(endDate);
      final start = AppDateUtils.startOfDay(latest.startDate);
      if (end.isBefore(start)) {
        throw Exception('结束日期不能早于开始日期');
      }

      final updated = PeriodRecord(
        id: latest.id,
        startDate: start,
        endDate: end,
        createdAt: latest.createdAt,
      );
      await _repository.savePeriodRecord(updated);
      await _saveCycleFromPeriod(
        start: start,
        lengthDays: updated.effectiveLengthDays,
      );
      await _reschedulePeriodReminder();
      _refreshProviders();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> _saveCycleFromPeriod({
    required DateTime start,
    required int lengthDays,
  }) async {
    final existing = await _repository.getMenstrualCycle();
    await _repository.saveMenstrualCycle(
      MenstrualCycle(
        id: 1,
        lastPeriodStart: start,
        averageCycleDays: existing?.averageCycleDays ?? 28,
        periodLengthDays: lengthDays,
      ),
    );
  }

  Future<void> _reschedulePeriodReminder() async {
    final settings = await _repository.getSettings();
    if (!settings.periodReminderEnabled) {
      await _notifications.cancelPeriodReminders();
      return;
    }
    final cycle = await _repository.getMenstrualCycle();
    if (cycle == null) {
      return;
    }
    await _notifications.schedulePeriodReminders(
      CalculatePeriodReminderDate().nextStartAfterToday(
        cycle,
        DateTime.now(),
      ),
    );
  }

  void _refreshProviders() {
    _ref.invalidate(homeViewModelProvider);
    _ref.invalidate(periodRecordsProvider);
  }
}

final periodViewModelProvider =
    StateNotifierProvider<PeriodViewModel, AsyncValue<void>>((ref) {
  return PeriodViewModel(
    ref.watch(careRepositoryProvider),
    ref.watch(notificationServiceProvider),
    ref,
  );
});
