class WaterRecord {
  const WaterRecord({
    this.id,
    required this.amountMl,
    required this.recordedAt,
  });

  final int? id;
  final int amountMl;
  final DateTime recordedAt;
}
