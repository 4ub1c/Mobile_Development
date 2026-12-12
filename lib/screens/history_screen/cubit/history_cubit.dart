import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/db_provider.dart';
import 'history_state.dart';

// Загружает и удаляет сохранённые расчёты
class HistoryCubit extends Cubit<HistoryState> {
  final DBProvider _dbProvider;
  HistoryCubit(this._dbProvider)
      : super(const HistoryInitialState());
      
  Future<void> loadHistory() async {
    emit(const HistoryLoadingState());

    try {
      final records = await _dbProvider.getAllCalculations();
      emit(HistoryLoadedState(records: records));
    } catch (error) {
      emit(HistoryErrorState(message: 'Не удалось загрузить историю: $error'));
    }
  }

  Future<void> deleteCalculation(int id) async {
    try {
      await _dbProvider.deleteCalculation(id);
      await loadHistory();
    } catch (error) {
      emit(HistoryErrorState(message: 'Не удалось удалить запись: $error'));
    }
  }

  Future<void> deleteAllCalculations() async {
    try {
      await _dbProvider.deleteAllCalculations();
      await loadHistory();
    } catch (error) {
      emit(HistoryErrorState(message: 'Не удалось очистить историю: $error'));
    }
  }
}
