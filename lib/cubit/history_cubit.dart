import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._weatherBox, this._calculationBox) : super(const HistoryLoading()) {
    loadHistory();
  }

  final Box<Map> _weatherBox;
  final Box<Map> _calculationBox;

  void loadHistory() {
    final weatherItems = _weatherBox.values
        .map((item) => Map<String, dynamic>.from(item))
        .toList()
        .reversed
        .toList();
    final calculationItems = _calculationBox.values
        .map((item) => Map<String, dynamic>.from(item))
        .toList()
        .reversed
        .toList();

    emit(HistoryLoaded(
      weatherItems: weatherItems,
      calculationItems: calculationItems,
    ));
  }

  Future<void> addCalculation({
    required double input,
    required double result,
    required String direction,
  }) async {
    await _calculationBox.add({
      'input': input,
      'result': result,
      'direction': direction,
      'createdAt': DateTime.now().toIso8601String(),
    });
    loadHistory();
  }

  Future<void> clearWeatherHistory() async {
    await _weatherBox.clear();
    loadHistory();
  }

  Future<void> clearCalculationHistory() async {
    await _calculationBox.clear();
    loadHistory();
  }
}
