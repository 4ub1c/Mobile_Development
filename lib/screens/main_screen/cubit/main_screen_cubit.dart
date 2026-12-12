import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/app_preferences.dart';
import '../../../data/calculation_record.dart';
import '../../../data/db_provider.dart';
import 'main_screen_state.dart';

// Выполняет расчёт и сохраняет запись в SQLite и SharedPreferences
class MainScreenCubit extends Cubit<MainScreenState> {
  final DBProvider _dbProvider;
  final AppPreferences _preferences;

  double? _lastA;
  double? _lastB;
  bool _agreed = false;

  
  MainScreenCubit(
      this._dbProvider,
      this._preferences,
    ) : super(MainScreenInputState());

  // Загружает настройки SharedPreferences при запуске приложения
  Future<void> initialize() async {
    try {
      _agreed = await _preferences.getAgreement();
      _lastA = await _preferences.getLastA();
      _lastB = await _preferences.getLastB();

      emit(
        MainScreenInputState(
          lastA: _lastA,
          lastB: _lastB,
          agreed: _agreed,
        ),
      );
    } catch (error) {
      emit(
        MainScreenInputState(
          agreed: _agreed,
          errorMessage: 'Не удалось загрузить настройки: $error',
        ),
      );
    }
  }

  // Сохраняет согласие пользователя в SharedPreferences
  Future<void> saveAgreement(bool value) async {
    _agreed = value;
    await _preferences.saveAgreement(value);
  }

  // Рассчитывает куб суммы, записывает исходные данные и результаты в SQLite
  Future<void> calculateAndSave({
    required double a,
    required double b,
  }) async {
    emit(const MainScreenSavingState());

    try {
      final double sum = a + b;
      final double a3 = a * a * a;
      final double term1 = 3 * a * a * b;
      final double term2 = 3 * a * b * b;
      final double b3 = b * b * b;
      final double cubeOfSum = sum * sum * sum;
      final double expansionSum = a3 + term1 + term2 + b3;

      final CalculationRecord newRecord = CalculationRecord(
        a: a,
        b: b,
        sum: sum,
        a3: a3,
        term1: term1,
        term2: term2,
        b3: b3,
        cubeOfSum: cubeOfSum,
        expansionSum: expansionSum,
        createdAt: DateTime.now().toIso8601String(),
      );

      // Сначала сохраняем полную запись в SQLite
      final int newId = await _dbProvider.insertCalculation(newRecord);

      // Затем сохраняем последние введённые числа в SharedPreferences
      await _preferences.saveLastInput(a: a, b: b);
      _lastA = a;
      _lastB = b;

      emit(
        MainScreenResultState(
          record: newRecord.copyWith(id: newId),
        ),
      );
    } catch (error) {
      emit(
        MainScreenInputState(
          lastA: a,
          lastB: b,
          agreed: _agreed,
          errorMessage: 'Не удалось сохранить расчёт: $error',
        ),
      );
    }
  }

  // Возвращает интерфейс к форме ввода без перехода Navigator
  void returnToInput() {
    emit(
      MainScreenInputState(
        lastA: _lastA,
        lastB: _lastB,
        agreed: _agreed,
      ),
    );
  }
}
