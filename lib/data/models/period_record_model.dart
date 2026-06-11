import '../../domain/entities/period_record.dart';

class PeriodRecordModel extends PeriodRecord {
  const PeriodRecordModel({
    super.id,
    required super.startDate,
    super.endDate,
    required super.createdAt,
  });

  factory PeriodRecordModel.fromMap(Map<String, Object?> map) {
    return PeriodRecordModel(
      id: map['id'] as int?,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: map['end_date'] == null
          ? null
          : DateTime.parse(map['end_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory PeriodRecordModel.fromEntity(PeriodRecord record) {
    return PeriodRecordModel(
      id: record.id,
      startDate: record.startDate,
      endDate: record.endDate,
      createdAt: record.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
