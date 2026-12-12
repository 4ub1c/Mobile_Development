import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/calculation_record.dart';
import '../../utils/date_formatter.dart';
import '../history_screen/history_screen_provider.dart';
import 'cubit/main_screen_cubit.dart';
import 'cubit/main_screen_state.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _aController = TextEditingController();
  final TextEditingController _bController = TextEditingController();

  bool _agreed = false;
  bool _preferencesLoaded = false;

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

    final double? number =
        double.tryParse(value.trim().replaceAll(',', '.'));

    if (number == null || !number.isFinite) {
      return '$fieldName должно быть числом';
    }

    return null;
  }

  String _formatNumber(double value) {
    final String fixed = value.toStringAsFixed(4);
    return fixed
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  Future<void> _submit() async {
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

    await context.read<MainScreenCubit>().calculateAndSave(a: a, b: b);
  }

  Future<void> _changeAgreement(bool value) async {
    setState(() {
      _agreed = value;
    });

    try {
      await context.read<MainScreenCubit>().saveAgreement(value);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось сохранить настройку: $error')),
      );
    }
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const HistoryScreenProvider(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainScreenCubit, MainScreenState>(
      listener: (context, state) {
        if (state is MainScreenInputState) {
          if (!_preferencesLoaded) {
            if (state.lastA != null) {
              _aController.text = _formatNumber(state.lastA!);
            }
            if (state.lastB != null) {
              _bController.text = _formatNumber(state.lastB!);
            }
            _agreed = state.agreed;
            _preferencesLoaded = true;
            setState(() {});
          }

          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        String appBarTitle = 'Скажепов Александр Владимирович';
        if (state is MainScreenResultState) {
          appBarTitle = 'Результат расчёта';
        }

        Widget screenBody;
        if (state is MainScreenLoadingState) {
          screenBody = const Center(child: CircularProgressIndicator());
        } else if (state is MainScreenResultState) {
          screenBody = _buildResult(state.record);
        } else {
          final bool isSaving = state is MainScreenSavingState;
          screenBody = _buildInput(isSaving: isSaving);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(appBarTitle, style: const TextStyle(fontSize: 20)),
            centerTitle: true,
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'История расчётов',
              onPressed: _openHistory,
            ),
          ),
          body: screenBody,
        );
      },
    );
  }

  Widget _buildInput({required bool isSaving}) {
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
              onChanged: isSaving
                  ? null
                  : (value) {
                      final bool newValue = value ?? false;
                      _changeAgreement(newValue);
                    },
              title: const Text('Согласен(а) на обработку данных'),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isSaving ? null : _submit,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.calculate),
              label: Text(
                isSaving ? 'Сохранение...' : 'Рассчитать',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(CalculationRecord record) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _rowCard('Число a', _formatNumber(record.a)),
            _rowCard('Число b', _formatNumber(record.b)),
            _rowCard('Сумма (a + b)', _formatNumber(record.sum)),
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
                    Text('a³ = ${_formatNumber(record.a3)}'),
                    Text('3a²b = ${_formatNumber(record.term1)}'),
                    Text('3ab² = ${_formatNumber(record.term2)}'),
                    Text('b³ = ${_formatNumber(record.b3)}'),
                    const Divider(height: 20),
                    Text(
                      'Проверка: сумма слагаемых = '
                      '${_formatNumber(record.expansionSum)}',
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
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        Text(
                          _formatNumber(record.cubeOfSum),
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
            const SizedBox(height: 12),
            Text(
              'Сохранено в истории: ${formatDateTime(record.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
