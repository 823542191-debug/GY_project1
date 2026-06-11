import '../../domain/entities/weather_info.dart';

class WeatherInfoModel extends WeatherInfo {
  const WeatherInfoModel({
    required super.locationName,
    required super.currentTemperature,
    required super.todayMinTemperature,
    required super.tomorrowMinTemperature,
    required super.tomorrowRainProbability,
    required super.weatherCode,
    required super.fetchedAt,
  });

  factory WeatherInfoModel.fromOpenMeteo(
    Map<String, dynamic> json, {
    required String locationName,
  }) {
    final daily = json['daily'] as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>;
    final minTemperatures = daily['temperature_2m_min'] as List<dynamic>;
    final rainProbabilities =
        daily['precipitation_probability_max'] as List<dynamic>;

    return WeatherInfoModel(
      locationName: locationName,
      currentTemperature: (current['temperature_2m'] as num).toDouble(),
      todayMinTemperature: (minTemperatures[0] as num).toDouble(),
      tomorrowMinTemperature: (minTemperatures[1] as num).toDouble(),
      tomorrowRainProbability: (rainProbabilities[1] as num).round(),
      weatherCode: (current['weather_code'] as num).round(),
      fetchedAt: DateTime.now(),
    );
  }
}
