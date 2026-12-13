abstract class HistoryState {
  const HistoryState();
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final List<Map<String, dynamic>> weatherItems;
  final List<Map<String, dynamic>> calculationItems;

  const HistoryLoaded({
    required this.weatherItems,
    required this.calculationItems,
  });
}
