import '../../domain/entities/weather_info.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/remote/weather_api_client.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl(this._client);

  final WeatherApiClient _client;

  @override
  Future<WeatherInfo> getCurrentLocationWeather() {
    return _client.fetchCurrentLocationWeather();
  }
}
