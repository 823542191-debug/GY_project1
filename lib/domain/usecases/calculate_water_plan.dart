class CalculateWaterPlan {
  static const List<String> reminderTimes = <String>[
    '08:00',
    '10:00',
    '12:00',
    '14:00',
    '16:00',
    '18:00',
    '20:00',
  ];

  int dailyGoalMl(double weightKg) => (weightKg * 35).round();

  int amountPerReminder(int dailyGoalMl) {
    return (dailyGoalMl / reminderTimes.length).round();
  }
}
