import '../../core/utils/date_utils.dart';

class PeriodRecord {
  const PeriodRecord({
    this.id,
    required this.startDate,
    this.endDate,
    required this.createdAt,
  });

  final int? id;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;

  DateTime get effectiveEndDate {
    return endDate ??
        AppDateUtils.startOfDay(startDate).add(
          const Duration(days: 7),
        );
  }

  int get effectiveLengthDays {
    final start = AppDateUtils.startOfDay(startDate);
    final end = AppDateUtils.startOfDay(effectiveEndDate);
    return end.difference(start).inDays.clamp(1, 60).toInt();
  }

  bool isActiveOn(DateTime day) {
    final value = AppDateUtils.startOfDay(day);
    final start = AppDateUtils.startOfDay(startDate);
    final end = AppDateUtils.startOfDay(effectiveEndDate);
    return !value.isBefore(start) && value.isBefore(end);
  }
}
