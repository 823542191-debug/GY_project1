class MenstrualCycle {
  const MenstrualCycle({
    required this.id,
    required this.lastPeriodStart,
    required this.averageCycleDays,
    required this.periodLengthDays,
  });

  final int id;
  final DateTime lastPeriodStart;
  final int averageCycleDays;
  final int periodLengthDays;

  DateTime nextPeriodStart(DateTime today) {
    var next = DateTime(
      lastPeriodStart.year,
      lastPeriodStart.month,
      lastPeriodStart.day,
    );
    final normalizedToday = DateTime(today.year, today.month, today.day);
    while (next.isBefore(normalizedToday)) {
      next = next.add(Duration(days: averageCycleDays));
    }
    return next;
  }

  int daysUntilNextPeriod(DateTime today) {
    final normalizedToday = DateTime(today.year, today.month, today.day);
    return nextPeriodStart(today).difference(normalizedToday).inDays;
  }

  DateTime ovulationDate(DateTime today) {
    return nextPeriodStart(today).subtract(const Duration(days: 14));
  }

  DateTime fertileWindowStart(DateTime today) {
    return ovulationDate(today).subtract(const Duration(days: 5));
  }

  DateTime fertileWindowEnd(DateTime today) {
    return ovulationDate(today).add(const Duration(days: 1));
  }
}
