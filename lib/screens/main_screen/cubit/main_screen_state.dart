import '../../../data/calculation_record.dart';

abstract class MainScreenState {
  const MainScreenState();
}

// Состояние загрузки сохранённых настроек
class MainScreenLoadingState extends MainScreenState {
  const MainScreenLoadingState();
}

// Состояние ввода чисел
class MainScreenInputState extends MainScreenState {
  final double? lastA;
  final double? lastB;
  final bool agreed;
  final String? errorMessage;

  const MainScreenInputState({
    this.lastA,
    this.lastB,
    this.agreed = false,
    this.errorMessage,
  });
}

// Состояние сохранения расчёта в базу данных
class MainScreenSavingState extends MainScreenState {
  const MainScreenSavingState();
}

// Состояние отображения результата
class MainScreenResultState extends MainScreenState {
  final CalculationRecord record;

  const MainScreenResultState({required this.record});
}
