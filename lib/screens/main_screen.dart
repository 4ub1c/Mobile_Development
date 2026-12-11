import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/main_screen_cubit.dart';
import 'cubit/main_screen_state.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _formKey = GlobalKey<FormState>();
  final _aController = TextEditingController();
  final _bController = TextEditingController();

  bool _agreed = false;

  @override
  void dispose() {
    _aController.dispose();
    _bController.dispose();
    super.dispose();
  }

  String? _validateNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите $fieldName';
    }

    final number = double.tryParse(value.trim().replaceAll(',', '.'));
    if (number == null || !number.isFinite) {
      return '$fieldName должно быть конечным числом';
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Подтвердите согласие на обработку данных'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final double a =
        double.parse(_aController.text.trim().replaceAll(',', '.'));
    final double b =
        double.parse(_bController.text.trim().replaceAll(',', '.'));

    FocusScope.of(context).unfocus();

    // Передаем исходные числа в Cubit
    context.read<MainScreenCubit>().calculate(a: a, b: b);
  }

  String _fmt(double value) {
    final String fixed = value.toStringAsFixed(4);
    return fixed
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainScreenCubit, MainScreenState>(
      builder: (context, state) {
        final bool isResult = state is MainScreenResultState;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isResult
                  ? 'Результат расчёта'
                  : 'Скажепов Александр Владимирович',
              style: TextStyle(fontSize: isResult ? 20 : 21),
            ),
            centerTitle: true,
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          body: state is MainScreenResultState
              ? _buildResult(context, state)
              : _buildInput(),
        );
      },
    );
  }

  Widget _buildInput() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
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
            TextFormField(
              controller: _aController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^-?[0-9]*[.,]?[0-9]*'),
                ),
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
            TextFormField(
              controller: _bController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^-?[0-9]*[.,]?[0-9]*'),
                ),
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
            CheckboxListTile(
              value: _agreed,
              onChanged: (value) {
                setState(() => _agreed = value ?? false);
              },
              title: const Text('Согласен(а) на обработку данных'),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.calculate),
              label: const Text(
                'Рассчитать',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(
    BuildContext context,
    MainScreenResultState state,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _rowCard('Число a', _fmt(state.a)),
            _rowCard('Число b', _fmt(state.b)),
            _rowCard('Сумма (a + b)', _fmt(state.sum)),
            const SizedBox(height: 10),
            Card(
              color: Colors.deepPurple.shade50,
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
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
                    Text('a³ = ${_fmt(state.a3)}'),
                    Text('3a²b = ${_fmt(state.term1)}'),
                    Text('3ab² = ${_fmt(state.term2)}'),
                    Text('b³ = ${_fmt(state.b3)}'),
                    const Divider(height: 20),
                    Text(
                      'Проверка: сумма слагаемых = '
                      '${_fmt(state.expansionSum)}',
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
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '(a + b)³ =',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          _fmt(state.cubeOfSum),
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
                onPressed: () {
                  context.read<MainScreenCubit>().returnToInput();
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text('Вернуться к вводу данных'),
              ),
            ),
          ],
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
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
