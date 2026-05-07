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
      ];
}
