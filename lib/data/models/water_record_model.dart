import '../../domain/entities/water_record.dart';

class WaterRecordModel extends WaterRecord {
  const WaterRecordModel({
    super.id,
    required super.amountMl,
    required super.recordedAt,
  });

  factory WaterRecordModel.fromMap(Map<String, Object?> map) {
    return WaterRecordModel(
      id: map['id'] as int?,
      amountMl: map['amount_ml'] as int,
      recordedAt: DateTime.parse(map['recorded_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'amount_ml': amountMl,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }
}
