import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_weather_usecase.dart';
import 'weather_event.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetWeatherUseCase getWeatherUseCase;

  WeatherBloc({required this.getWeatherUseCase}) : super(WeatherEmpty()) {
    on<GetWeatherEvent>((event, emit) async {
      emit(WeatherLoading());
      try {
        final result = await getWeatherUseCase.execute(event.lat, event.lon);
        emit(WeatherLoaded(result));
      } catch (e) {
        emit(const WeatherError("Failed to fetch weather"));
      }
    });
  }

}
