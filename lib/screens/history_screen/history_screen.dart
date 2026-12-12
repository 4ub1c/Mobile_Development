import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/calculation_record.dart';
import '../../utils/date_formatter.dart';
import 'cubit/history_cubit.dart';
import 'cubit/history_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _formatNumber(double value) {
    final String fixed = value.toStringAsFixed(4);
    return fixed
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Удалить запись?'),
          content: const Text('Эта запись будет удалена из истории расчётов.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<HistoryCubit>().deleteCalculation(id);
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Очистить всю историю?'),
          content: const Text('Все сохранённые расчёты будут удалены.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Очистить'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context.read<HistoryCubit>().deleteAllCalculations();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История расчётов'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Очистить историю',
            onPressed: () => _confirmDeleteAll(context),
          ),
        ],
      ),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state is HistoryLoadingState || state is HistoryInitialState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HistoryErrorState) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        context.read<HistoryCubit>().loadHistory();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is HistoryLoadedState) {
            if (state.records.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => context.read<HistoryCubit>().loadHistory(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 180),
                    Icon(Icons.history, size: 64, color: Colors.grey),
                    SizedBox(height: 12),
                    Center(
                      child: Text(
                        'История пока пуста',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    SizedBox(height: 8),
                    Center(
                      child: Text('Выполните расчёт, чтобы он появился здесь.'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => context.read<HistoryCubit>().loadHistory(),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: state.records.length,
                itemBuilder: (context, index) {
                  final CalculationRecord record = state.records[index];
                  return _buildRecordCard(context, record);
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, CalculationRecord record) {
    String title = 'Расчёт';
    if (record.id != null) {
      title = 'Расчёт №${record.id}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Удалить запись',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    final int? id = record.id;
                    if (id != null) {
                      _confirmDelete(context, id);
                    }
                  },
                ),
              ],
            ),
            Text('Дата: ${formatDateTime(record.createdAt)}'),
            const Divider(),
            Text('a = ${_formatNumber(record.a)}'),
            Text('b = ${_formatNumber(record.b)}'),
            Text('Сумма (a + b) = ${_formatNumber(record.sum)}'),
            const SizedBox(height: 6),
            Text('a³ = ${_formatNumber(record.a3)}'),
            Text('3a²b = ${_formatNumber(record.term1)}'),
            Text('3ab² = ${_formatNumber(record.term2)}'),
            Text('b³ = ${_formatNumber(record.b3)}'),
            const Divider(),
            Text(
              '(a + b)³ = ${_formatNumber(record.cubeOfSum)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            Text(
              'Проверка суммы слагаемых: '
              '${_formatNumber(record.expansionSum)}',
            ),
          ],
        ),
      ),
    );
  }
}
