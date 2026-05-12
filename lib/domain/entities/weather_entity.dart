import 'package:equatable/equatable.dart';

class WeatherEntity extends Equatable {
  final String cityName;
  final double temperature;
  final String condition;
  final String description;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final double visibility;
  final DateTime sunrise;
  final DateTime sunset;
  final int weatherId;
  final double tempMax;
  final double tempMin;
  final double feelsLike;
  final double uvIndex;
  final int aqi;
  final int rainProbability;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  const WeatherEntity({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.weatherId,
    required this.tempMax,
    required this.tempMin,
    required this.feelsLike,
    required this.uvIndex,
    required this.aqi,
    required this.rainProbability,
    this.hourly = const [],
    this.daily = const [],
  });

  @override
  List<Object?> get props => [
        cityName,
        temperature,
        condition,
        description,
        humidity,
        windSpeed,
        pressure,
        visibility,
        sunrise,
        sunset,
        weatherId,
        tempMax,
        tempMin,
        feelsLike,
        uvIndex,
        aqi,
        rainProbability,
        hourly,
        daily,
      ];
}

class HourlyForecast extends Equatable {
  final DateTime time;
  final double temp;
  final String condition;

  const HourlyForecast({required this.time, required this.temp, required this.condition});

  @override
  List<Object?> get props => [time, temp, condition];
}

class DailyForecast extends Equatable {
  final String day;
  final double maxTemp;
  final double minTemp;
  final String condition;

  const DailyForecast({required this.day, required this.maxTemp, required this.minTemp, required this.condition});

  @override
  List<Object?> get props => [day, maxTemp, minTemp, condition];
}
