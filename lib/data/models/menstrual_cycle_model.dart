import '../../domain/entities/menstrual_cycle.dart';

class MenstrualCycleModel extends MenstrualCycle {
  const MenstrualCycleModel({
    required super.id,
    required super.lastPeriodStart,
    required super.averageCycleDays,
    required super.periodLengthDays,
  });

  factory MenstrualCycleModel.fromMap(Map<String, Object?> map) {
    return MenstrualCycleModel(
      id: map['id'] as int,
      lastPeriodStart: DateTime.parse(map['last_period_start'] as String),
      averageCycleDays: map['average_cycle_days'] as int,
      periodLengthDays: map['period_length_days'] as int,
    );
  }

  factory MenstrualCycleModel.fromEntity(MenstrualCycle cycle) {
    return MenstrualCycleModel(
      id: cycle.id,
      lastPeriodStart: cycle.lastPeriodStart,
      averageCycleDays: cycle.averageCycleDays,
      periodLengthDays: cycle.periodLengthDays,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'last_period_start': lastPeriodStart.toIso8601String(),
      'average_cycle_days': averageCycleDays,
      'period_length_days': periodLengthDays,
    };
  }
}
