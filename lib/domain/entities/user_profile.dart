enum Gender { female, male, other }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.createdAt,
  });

  final int id;
  final Gender gender;
  final int age;
  final double heightCm;
  final double weightKg;
  final DateTime createdAt;

  int get dailyWaterGoalMl => (weightKg * 35).round();
}
