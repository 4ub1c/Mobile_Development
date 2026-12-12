import '../../../data/calculation_record.dart';

abstract class HistoryState {
  const HistoryState();
}

class HistoryInitialState extends HistoryState {
  const HistoryInitialState();
}

class HistoryLoadingState extends HistoryState {
  const HistoryLoadingState();
}

class HistoryLoadedState extends HistoryState {
  final List<CalculationRecord> records;

  const HistoryLoadedState({required this.records});
}

class HistoryErrorState extends HistoryState {
  final String message;

  const HistoryErrorState({required this.message});
}
