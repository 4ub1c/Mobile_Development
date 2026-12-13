import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/history_cubit.dart';
import '../services/pressure_converter.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _valueController = TextEditingController();
  String _direction = 'HPA_TO_MMHG';
  double? _result;
  String? _error;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _calculate() async {
    final input = double.tryParse(
      _valueController.text.trim().replaceAll(',', '.'),
    );
    if (input == null || !input.isFinite || input <= 0) {
      setState(() {
        _error = 'Введите корректное положительное значение давления.';
        _result = null;
      });
      return;
    }

    final bool hpaToMmhg = _direction == 'HPA_TO_MMHG';
    final output = hpaToMmhg
        ? PressureConverter.hPaToMmHg(input)
        : PressureConverter.mmHgToHpa(input);
    final directionLabel = hpaToMmhg
        ? 'hPa → мм рт. ст.'
        : 'мм рт. ст. → hPa';

    await context.read<HistoryCubit>().addCalculation(
          input: input,
          result: output,
          direction: directionLabel,
        );

    if (!mounted) return;
    setState(() {
      _result = output;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hpaToMmhg = _direction == 'HPA_TO_MMHG';
    final inputUnit = hpaToMmhg ? 'hPa' : 'мм рт. ст.';
    final outputUnit = hpaToMmhg ? 'мм рт. ст.' : 'hPa';

    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер давления')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.speed, size: 64),
          const SizedBox(height: 12),
          Text(
            'Перевод атмосферного давления',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '1 hPa = 0,750061683 мм рт. ст.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            value: _direction,
            decoration: const InputDecoration(
              labelText: 'Направление перевода',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'HPA_TO_MMHG',
                child: Text('hPa → мм рт. ст.'),
              ),
              DropdownMenuItem(
                value: 'MMHG_TO_HPA',
                child: Text('мм рт. ст. → hPa'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _direction = value;
                _result = null;
                _error = null;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _valueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Значение давления',
              border: const OutlineInputBorder(),
              suffixText: inputUnit,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Рассчитать'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              textAlign: TextAlign.center,
            ),
          ],
          if (_result != null) ...[
            const SizedBox(height: 24),
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Text('Результат перевода'),
                    const SizedBox(height: 8),
                    Text(
                      '${_result!.toStringAsFixed(2)} $outputUnit',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hpaToMmhg
                          ? 'Формула: мм рт. ст. = hPa × 0,750061683'
                          : 'Формула: hPa = мм рт. ст. ÷ 0,750061683',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Результат автоматически сохранён в истории расчётов.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }
}
