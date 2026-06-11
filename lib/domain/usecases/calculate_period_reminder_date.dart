import '../../core/utils/date_utils.dart';
import '../entities/menstrual_cycle.dart';

class CalculatePeriodReminderDate {
  DateTime nextStartAfterToday(MenstrualCycle cycle, DateTime today) {
    var next = AppDateUtils.startOfDay(cycle.lastPeriodStart);
    final normalizedToday = AppDateUtils.startOfDay(today);
    while (!next.isAfter(normalizedToday)) {
      next = next.add(Duration(days: cycle.averageCycleDays));
    }
    return next;
  }
}
