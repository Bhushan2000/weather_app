import 'package:dio/dio.dart';
import '../models/weather_model.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherModel> getWeather(double lat, double lon);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;

  WeatherRemoteDataSourceImpl({required this.dio});

  @override
  Future<WeatherModel> getWeather(double lat, double lon) async {
    // Fetch weather data
    final weatherResponse = await dio.get(
      "https://api.open-meteo.com/v1/forecast",
      queryParameters: {
        'latitude': lat,
        'longitude': lon,
        'current': 'temperature_2m,relative_humidity_2m,weather_code,pressure_msl,wind_speed_10m,visibility,apparent_temperature',
        'hourly': 'temperature_2m,weather_code,precipitation_probability',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max',
        'timezone': 'auto',
      },
    );

    // Fetch Air Quality data
    final aqiResponse = await dio.get(
      "https://air-quality-api.open-meteo.com/v1/air-quality",
      queryParameters: {
        'latitude': lat,
        'longitude': lon,
        'current': 'european_aqi',
      },
    );

    if (weatherResponse.statusCode == 200 && aqiResponse.statusCode == 200) {
      final combinedData = Map<String, dynamic>.from(weatherResponse.data);
      combinedData['aqi_current'] = aqiResponse.data['current'];
      
      return WeatherModel.fromJson(combinedData);
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}
