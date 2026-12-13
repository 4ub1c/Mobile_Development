import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../models/weather_data.dart';
import '../services/weather_api_service.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._api, this._historyBox) : super(const WeatherInitial());

  final WeatherApiService _api;
  final Box<Map> _historyBox;

  Future<void> loadWeather(String city) async {
    emit(const WeatherLoading());
    try {
      final weather = await _api.fetchWeather(city);
      await _historyBox.add(weather.toMap());
      emit(WeatherLoaded(weather));
    } catch (error) {
      emit(WeatherError(_readableError(error)));
    }
  }

  String _readableError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    if (message.contains('SocketException') ||
        message.contains('Failed host lookup')) {
      return 'Не удалось подключиться к интернету. Проверьте соединение и повторите попытку.';
    }
    if (message.toLowerCase().contains('timeout')) {
      return 'Сервер долго не отвечает. Попробуйте ещё раз.';
    }
    return message;
  }

  @override
  Future<void> close() {
    _api.dispose();
    return super.close();
  }
}
