// Базовый класс состояний главного экрана
abstract class MainScreenState {
  const MainScreenState();
}

// Состояние, в котором пользователь вводит исходные числа
class MainScreenInputState extends MainScreenState {
  const MainScreenInputState();
}

// Состояние отображения результата вычислений.
class MainScreenResultState extends MainScreenState {
  final double a;
  final double b;
  final double sum;
  final double a3;
  final double term1;
  final double term2;
  final double b3;
  final double cubeOfSum;
  final double expansionSum;

  const MainScreenResultState({
    required this.a,
    required this.b,
    required this.sum,
    required this.a3,
    required this.term1,
    required this.term2,
    required this.b3,
    required this.cubeOfSum,
    required this.expansionSum,
  });
}
