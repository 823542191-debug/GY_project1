import '../entities/weather_info.dart';

abstract class WeatherRepository {
  Future<WeatherInfo> getCurrentLocationWeather();
}
