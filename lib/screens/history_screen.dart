import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('История'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.cloud_outlined), text: 'Погода'),
              Tab(icon: Icon(Icons.speed), text: 'Расчёты'),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Обновить историю',
              onPressed: () => context.read<HistoryCubit>().loadHistory(),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            if (state is HistoryLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is! HistoryLoaded) return const SizedBox.shrink();
            return TabBarView(
              children: [
                _WeatherHistoryList(items: state.weatherItems),
                _CalculationHistoryList(items: state.calculationItems),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WeatherHistoryList extends StatelessWidget {
  const _WeatherHistoryList({required this.items});
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyHistory(text: 'История запросов погоды пока пуста.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final date = DateTime.tryParse(item['observedAt']?.toString() ?? '');
        final pressure = _number(item['pressureHpa']);
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.speed)),
            title: Text(
              '${item['city'] ?? 'Город'}${item['country'] == null || item['country'] == '' ? '' : ', ${item['country']}'}',
            ),
            subtitle: Text(
              '$pressure hPa • ${_formatDate(date)}',
              maxLines: 2,
            ),
            trailing: const Text('давление'),
          ),
        );
      },
    );
  }
}

class _CalculationHistoryList extends StatelessWidget {
  const _CalculationHistoryList({required this.items});
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyHistory(text: 'История расчётов пока пуста.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        final date = DateTime.tryParse(item['createdAt']?.toString() ?? '');
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.swap_horiz)),
            title: Text(item['direction']?.toString() ?? 'Перевод давления'),
            subtitle: Text(_formatDate(date)),
            trailing: Text(
              '${_number(item['input'])} → ${_number(item['result'])}',
              textAlign: TextAlign.end,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 52, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

String _number(dynamic value) {
  if (value is num) return value.toStringAsFixed(1);
  return value?.toString() ?? '0';
}

String _formatDate(DateTime? date) {
  if (date == null) return 'Время неизвестно';
  final local = date.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year} ${two(local.hour)}:${two(local.minute)}';
}
