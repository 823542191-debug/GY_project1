class WeatherInfo {
  const WeatherInfo({
    required this.locationName,
    required this.currentTemperature,
    required this.todayMinTemperature,
    required this.tomorrowMinTemperature,
    required this.tomorrowRainProbability,
    required this.weatherCode,
    required this.fetchedAt,
  });

  final String locationName;
  final double currentTemperature;
  final double todayMinTemperature;
  final double tomorrowMinTemperature;
  final int tomorrowRainProbability;
  final int weatherCode;
  final DateTime fetchedAt;

  bool get shouldBringUmbrella => tomorrowRainProbability > 60;

  bool get shouldAddClothes {
    return todayMinTemperature - tomorrowMinTemperature >= 5;
  }
}
