import 'package:shared_preferences/shared_preferences.dart';

// SharedPreferences хранит согласие пользователя и последние введённые числа
class AppPreferences {
  static const String _agreementKey = 'data_processing_agreement';
  static const String _lastAKey = 'last_input_a';
  static const String _lastBKey = 'last_input_b';

  Future<bool> getAgreement() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_agreementKey) ?? false;
  }

  Future<void> saveAgreement(bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_agreementKey, value);
  }

  Future<double?> getLastA() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_lastAKey);
  }

  Future<double?> getLastB() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_lastBKey);
  }

  Future<void> saveLastInput({required double a, required double b}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_lastAKey, a);
    await prefs.setDouble(_lastBKey, b);
  }
}
