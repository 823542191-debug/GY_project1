import 'dart:convert';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../../models/weather_info_model.dart';

class WeatherApiClient {
  WeatherApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<WeatherInfoModel> fetchCurrentLocationWeather() async {
    final permission = await _ensureLocationPermission();
    if (!permission) {
      throw Exception('未获得定位权限，无法获取天气');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 12),
      ),
    );
    return fetchWeather(position.latitude, position.longitude);
  }

  Future<WeatherInfoModel> fetchWeather(
      double latitude, double longitude) async {
    final locationName = await _resolveLocationName(latitude, longitude);
    final uri =
        Uri.https('api.open-meteo.com', '/v1/forecast', <String, String>{
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'current': 'temperature_2m,weather_code',
      'daily': 'temperature_2m_min,precipitation_probability_max',
      'forecast_days': '2',
      'timezone': 'auto',
    });

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('天气接口请求失败：${response.statusCode}');
    }
    return WeatherInfoModel.fromOpenMeteo(
      jsonDecode(response.body) as Map<String, dynamic>,
      locationName: locationName,
    );
  }

  Future<String> _resolveLocationName(double latitude, double longitude) async {
    try {
      await setLocaleIdentifier('zh_CN');
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) {
        return '当前位置';
      }

      final place = placemarks.first;
      final city = _firstText(<String?>[
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
      ]);
      final district = _firstText(<String?>[
        place.subLocality,
        place.subAdministrativeArea == city
            ? null
            : place.subAdministrativeArea,
      ]);
      final parts = <String>[
        if (city != null) city,
        if (district != null && district != city) district,
      ];

      if (parts.isEmpty) {
        return '当前位置';
      }
      return parts.join(' ');
    } catch (_) {
      return '当前位置';
    }
  }

  String? _firstText(List<String?> values) {
    for (final value in values) {
      final text = value?.trim();
      if (text != null && text.isNotEmpty) {
        return text;
      }
    }
    return null;
  }

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
