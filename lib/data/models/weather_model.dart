import '../../domain/entities/weather_entity.dart';

class WeatherModel extends WeatherEntity {
  const WeatherModel({
    required super.cityName,
    required super.temperature,
    required super.condition,
    required super.description,
    required super.humidity,
    required super.windSpeed,
    required super.pressure,
    required super.visibility,
    required super.sunrise,
    required super.sunset,
    required super.weatherId,
    required super.tempMax,
    required super.tempMin,
    required super.feelsLike,
    required super.uvIndex,
    required super.aqi,
    required super.rainProbability,
    super.hourly,
    super.daily,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final hourly = json['hourly'];
    final daily = json['daily'];
    final aqiCurrent = json['aqi_current'];

    // Map Open-Meteo WMO weather codes to standard condition strings
    String mapWmoToCondition(int code) {
      if (code == 0) return 'Clear';
      if (code >= 1 && code <= 3) return 'Clouds';
      if (code >= 45 && code <= 48) return 'Clouds'; // Fog
      if (code >= 51 && code <= 67) return 'Rain';
      if (code >= 71 && code <= 77) return 'Snow';
      if (code >= 80 && code <= 82) return 'Rain';
      if (code >= 85 && code <= 86) return 'Snow';
      if (code >= 95 && code <= 99) return 'Thunderstorm';
      return 'Clear';
    }

    final hourlyData = <HourlyForecast>[];
    if (hourly != null) {
      final times = hourly['time'] as List;
      final temps = hourly['temperature_2m'] as List;
      final codes = hourly['weather_code'] as List;
      for (int i = 0; i < times.length; i++) {
        if (i >= 24) break; // Limit to next 24 hours
        hourlyData.add(HourlyForecast(
          time: DateTime.parse(times[i]),
          temp: (temps[i] as num).toDouble(),
          condition: mapWmoToCondition(codes[i]),
        ));
      }
    }

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dailyData = <DailyForecast>[];
    if (daily != null) {
      final times = daily['time'] as List;
      final maxTemps = daily['temperature_2m_max'] as List;
      final minTemps = daily['temperature_2m_min'] as List;
      final codes = daily['weather_code'] as List;
      for (int i = 0; i < times.length; i++) {
        final date = DateTime.parse(times[i]);
        dailyData.add(DailyForecast(
          day: days[date.weekday - 1],
          maxTemp: (maxTemps[i] as num).toDouble(),
          minTemp: (minTemps[i] as num).toDouble(),
          condition: mapWmoToCondition(codes[i]),
        ));
      }
    }

    return WeatherModel(
      // Format timezone string (e.g., "Asia/Kolkata" -> "Kolkata")
      cityName: (json['timezone'] as String?)?.split('/').last.replaceAll('_', ' ') ?? 'My Location',
      temperature: (current['temperature_2m'] as num).toDouble(),
      condition: mapWmoToCondition(current['weather_code']),
      description: mapWmoToCondition(current['weather_code']),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble() / 3.6,
      pressure: (current['pressure_msl'] as num).toInt(),
      visibility: (current['visibility'] as num).toDouble(),
      sunrise: DateTime.parse(daily['sunrise'][0]),
      sunset: DateTime.parse(daily['sunset'][0]),
      weatherId: current['weather_code'],
      tempMax: (daily['temperature_2m_max'][0] as num).toDouble(),
      tempMin: (daily['temperature_2m_min'][0] as num).toDouble(),
      feelsLike: (current['apparent_temperature'] as num).toDouble(),
      uvIndex: (daily['uv_index_max'][0] as num).toDouble(),
      aqi: (aqiCurrent['european_aqi'] as num).toInt(),
      rainProbability: (hourly['precipitation_probability'][0] as num).toInt(),
      hourly: hourlyData,
      daily: dailyData,
    );
  }
}
