import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_service.dart';
import '../../domain/entities/menstrual_cycle.dart';
import '../../domain/entities/period_record.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/care_repository.dart';
import '../../domain/usecases/calculate_period_reminder_date.dart';
import '../../domain/usecases/calculate_water_plan.dart';
import '../providers/app_providers.dart';

class OnboardingViewModel extends StateNotifier<AsyncValue<void>> {
  OnboardingViewModel(this._repository, this._notifications)
      : super(const AsyncValue.data(null));

  final CareRepository _repository;
  final NotificationService _notifications;

  Future<void> save({
    required Gender gender,
    required int age,
    required double heightCm,
    required double weightKg,
    required DateTime lastPeriodStart,
    required int averageCycleDays,
    required int periodLengthDays,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveUserProfile(
        UserProfile(
          id: 1,
          gender: gender,
          age: age,
          heightCm: heightCm,
          weightKg: weightKg,
          createdAt: DateTime.now(),
        ),
      );
      final cycle = MenstrualCycle(
        id: 1,
        lastPeriodStart: lastPeriodStart,
        averageCycleDays: averageCycleDays,
        periodLengthDays: periodLengthDays,
      );
      await _repository.saveMenstrualCycle(cycle);
      await _repository.savePeriodRecord(
        PeriodRecord(
          startDate: lastPeriodStart,
          endDate: lastPeriodStart.add(Duration(days: periodLengthDays)),
          createdAt: DateTime.now(),
        ),
      );
      await _notifications.scheduleDailyWaterReminders(
        CalculateWaterPlan.reminderTimes,
      );
      await _notifications.schedulePeriodReminders(
        CalculatePeriodReminderDate().nextStartAfterToday(
          cycle,
          DateTime.now(),
        ),
      );
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final onboardingViewModelProvider =
    StateNotifierProvider<OnboardingViewModel, AsyncValue<void>>((ref) {
  return OnboardingViewModel(
    ref.watch(careRepositoryProvider),
    ref.watch(notificationServiceProvider),
  );
});
