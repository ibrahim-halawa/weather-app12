import 'package:dio/dio.dart';

import 'models/city.dart';
import 'models/weather_data.dart';

/// All network calls live here. No widget talks to Dio directly.
class WeatherApi {
  const WeatherApi(this._dio);

  final Dio _dio;

  Future<List<City>> searchCities(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://geocoding-api.open-meteo.com/v1/search',
      queryParameters: {
        'name': query,
        'count': 10,
        'language': 'en',
        'format': 'json',
      },
    );

    // When nothing matches, the API leaves out the "results" key.
    final results = response.data?['results'] as List<dynamic>?;
    if (results == null) return [];

    return results
        .map((item) => City.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<WeatherData> fetchWeather(double latitude, double longitude) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://api.open-meteo.com/v1/forecast',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,relative_humidity_2m,'
            'apparent_temperature,wind_speed_10m,weather_code',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        'forecast_days': 7,
      },
    );

    return WeatherData.fromJson(response.data!);
  }
}
