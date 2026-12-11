import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Лабораторная 3. Вариант 6, калькулятор кубов суммы',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const InputScreen(),
    );
  }
}

// Ввод данных

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  // Ключ формы
  final _formKey = GlobalKey<FormState>();

  // Контроллеры для чтения значений из полей ввода
  final _aController = TextEditingController();
  final _bController = TextEditingController();

  // Согласие на обработку данных
  bool _agreed = false;

  @override
  void dispose() {
    _aController.dispose();
    _bController.dispose();
    super.dispose();
  }

  // Валидатор числового поля, поле не пустое и содержит число
  String? _validateNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите $fieldName';
    }
    final num = double.tryParse(value.trim().replaceAll(',', '.'));
    if (num == null) {
      return '$fieldName должно быть числом';
    }
    return null; 
  }

  void _submit() {
    // validate() проверяет все валидаторы формы и показывает ошибки
    if (_formKey.currentState!.validate()) {
      if (!_agreed) {
        // Валидация чек-бокса
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Подтвердите согласие на обработку данных'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Чтение данных из полей через контроллеры
      final a = double.parse(_aController.text.trim().replaceAll(',', '.'));
      final b = double.parse(_bController.text.trim().replaceAll(',', '.'));

      // Переход на второй экран
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(a: a, b: b),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ФИО
      appBar: AppBar(
        title: const Text('Скажепов Александр Владимирович', style: TextStyle(fontSize: 21)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,        
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Калькулятор кубов суммы',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '(a + b)³ = a³ + 3a²b + 3ab² + b³',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.deepPurple),
              ),
              const SizedBox(height: 24),

              // Поле «Число a» — числовой формат ввода
              TextFormField(
                controller: _aController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      RegExp(r'^[-]?[0-9]*[.,]?[0-9]*')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Число a',
                  hintText: 'Например: 2',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.looks_one_outlined),
                ),
                validator: (value) => _validateNumber(value, 'число a'),
              ),
              const SizedBox(height: 16),

              // Поле «Число b» — числовой формат ввода
              TextFormField(
                controller: _bController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      RegExp(r'^[-]?[0-9]*[.,]?[0-9]*')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Число b',
                  hintText: 'Например: 3',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.looks_two_outlined),
                ),
                validator: (value) => _validateNumber(value, 'число b'),
              ),
              const SizedBox(height: 16),

              // Чек-бокс согласия на обработку данных
              CheckboxListTile(
                value: _agreed,
                onChanged: (value) => setState(() => _agreed = value!),
                title: const Text('Согласен(а) на обработку данных'),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              // Рассчитать
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.calculate),
                label: const Text('Рассчитать', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Результат

class ResultScreen extends StatelessWidget {
  // Параметры, переданные с первого экрана через Navigator.push
  final double a;
  final double b;

  const ResultScreen({super.key, required this.a, required this.b});

  // Убираем лишние нули (2.0 -> 2, 3.5 -> 3.5)
  String _fmt(double v) {
    final s = v.toStringAsFixed(4);
    final trimmed =
        s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    // Расчёты на втором экране
    final double cubeOfSum = (a + b) * (a + b) * (a + b); // (a+b)^3
    final double a3 = a * a * a;        // a^3
    final double b3 = b * b * b;        // b^3
    final double term1 = 3 * a * a * b; // 3*a^2*b
    final double term2 = 3 * a * b * b; // 3*a*b^2

    return Scaffold(
      appBar: AppBar(
        title: const Text('Результат расчёта'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        // Кнопка назад автоматически закрывает экран 
        leading: const BackButton(),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _rowCard('Число a', _fmt(a)),
              _rowCard('Число b', _fmt(b)),
              _rowCard('Сумма (a + b)', _fmt(a + b)),
              const SizedBox(height: 10),
              Card(
                color: Colors.deepPurple.shade50,
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '(a + b)³ = a³ + 3a²b + 3ab² + b³',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.deepPurple.shade700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text('a³ = ${_fmt(a3)}'),
                      Text('3a²b = ${_fmt(term1)}'),
                      Text('3ab² = ${_fmt(term2)}'),
                      Text('b³ = ${_fmt(b3)}'),
                      const Divider(height: 20),
                      Text(
                        'Проверка: сумма слагаемых = ${_fmt(a3 + term1 + term2 + b3)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.deepPurple,
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [                                            
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '(a + b)³ =',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                          Text(
                            _fmt(cubeOfSum),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  // Возврат на первый экран
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Вернуться к вводу данных'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Text(
              value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}