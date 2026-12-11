import 'package:flutter_bloc/flutter_bloc.dart';

import 'main_screen_state.dart';

// Cubit управляет состояниями калькулятора и выполняет все вычисления
class MainScreenCubit extends Cubit<MainScreenState> {
  MainScreenCubit() : super(const MainScreenInputState());

  // (a + b)^3 = a^3 + 3a^2b + 3ab^2 + b^3.
  void calculate({required double a, required double b}) {
    final double sum = a + b;
    final double a3 = a * a * a;
    final double term1 = 3 * a * a * b;
    final double term2 = 3 * a * b * b;
    final double b3 = b * b * b;
    final double cubeOfSum = sum * sum * sum;
    final double expansionSum = a3 + term1 + term2 + b3;

    emit(
      MainScreenResultState(
        a: a,
        b: b,
        sum: sum,
        a3: a3,
        term1: term1,
        term2: term2,
        b3: b3,
        cubeOfSum: cubeOfSum,
        expansionSum: expansionSum,
      ),
    );
  }

  // Возвращает приложение к состоянию ввода без Navigator
  void returnToInput() {
    emit(const MainScreenInputState());
  }
}
