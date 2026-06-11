import 'package:flutter_test/flutter_test.dart';
import 'package:gy_love_assistant/domain/entities/menstrual_cycle.dart';
import 'package:gy_love_assistant/domain/usecases/calculate_water_plan.dart';

void main() {
  test('daily water goal is weight multiplied by 35', () {
    expect(CalculateWaterPlan().dailyGoalMl(50), 1750);
  });

  test('period prediction returns today when today is expected start day', () {
    final cycle = MenstrualCycle(
      id: 1,
      lastPeriodStart: DateTime(2026, 5, 3),
      averageCycleDays: 28,
      periodLengthDays: 5,
    );

    expect(cycle.daysUntilNextPeriod(DateTime(2026, 5, 31)), 0);
  });
}
