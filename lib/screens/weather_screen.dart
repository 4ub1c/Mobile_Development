import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../cubit/history_cubit.dart';
import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';
import '../models/weather_data.dart';
import '../services/pressure_converter.dart';
import '../widgets/weather_detail_tile.dart';
import 'converter_screen.dart';
import 'developer_screen.dart';
import 'history_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({
    super.key,
    required this.onChangeApiKey,
  });

  final VoidCallback onChangeApiKey;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    _cityController = TextEditingController(text: 'Москва');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchWeather();
    });
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _searchWeather() async {
    await context.read<WeatherCubit>().loadWeather(_cityController.text);
    if (mounted) context.read<HistoryCubit>().loadHistory();
  }

  Future<void> _openPressureGraph(WeatherData weather) async {
    final latitude = weather.latitude.toStringAsFixed(3);
    final longitude = weather.longitude.toStringAsFixed(3);
    // Windy supports the pressure overlay in its public URL parameters.
    final uri = Uri.parse(
      'https://www.windy.com/?pressure,surface,$latitude,$longitude,6',
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось открыть карту давления.')),
      );
    }
  }

  void _openHistory() {
    // Новый маршрут создаётся Navigator-ом за пределами поддерева
    // WeatherScreen, поэтому передаём существующий HistoryCubit явно.
    final historyCubit = context.read<HistoryCubit>();

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: historyCubit,
          child: const HistoryScreen(),
        ),
      ),
    );
  }

  void _openConverter() {
    // ConverterScreen тоже сохраняет расчёты через HistoryCubit.
    final historyCubit = context.read<HistoryCubit>();

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: historyCubit,
          child: const ConverterScreen(),
        ),
      ),
    );
  }

  void _openDeveloper() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const DeveloperScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода и атмосферное давление'),
        actions: [
          IconButton(
            tooltip: 'История',
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Конвертер давления',
            onPressed: _openConverter,
            icon: const Icon(Icons.speed),
          ),
          IconButton(
            tooltip: 'Сменить API-ключ',
            onPressed: widget.onChangeApiKey,
            icon: const Icon(Icons.key),
          ),
          IconButton(
            tooltip: 'Разработчик',
            onPressed: _openDeveloper,
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            'Узнайте атмосферное давление в своём городе',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cityController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchWeather(),
                  decoration: const InputDecoration(
                    labelText: 'Город',
                    hintText: 'Например, Москва',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _searchWeather,
                style: FilledButton.styleFrom(padding: const EdgeInsets.all(17)),
                child: const Icon(Icons.search),
              ),
            ],
          ),
          const SizedBox(height: 20),
          BlocBuilder<WeatherCubit, WeatherState>(
            builder: (context, state) {
              if (state is WeatherInitial) return const _LoadingCard();
              if (state is WeatherLoading) return const _LoadingCard();
              if (state is WeatherError) {
                return _ErrorCard(message: state.message, onRetry: _searchWeather);
              }
              if (state is WeatherLoaded) {
                return _WeatherCard(
                  weather: state.weather,
                  onOpenGraph: () => _openPressureGraph(state.weather),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Погодные параметры поступают из Stormglass API. Название города '
            'преобразуется в координаты с помощью Open-Meteo Geocoding.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 42, horizontal: 20),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Получение погодных данных Stormglass...'),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.cloud_off, size: 42, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить запрос'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.weather, required this.onOpenGraph});

  final WeatherData weather;
  final VoidCallback onOpenGraph;

  String _formatOptional(double? value, String unit, {int decimals = 1}) {
    if (value == null) return 'Нет данных';
    return '${value.toStringAsFixed(decimals)} $unit';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pressureMmhg = PressureConverter.hPaToMmHg(weather.pressureHpa);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 20),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${weather.city}${weather.country.isEmpty ? '' : ', ${weather.country}'}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Icon(Icons.speed, size: 38),
                  const SizedBox(height: 6),
                  Text(
                    '${weather.pressureHpa.toStringAsFixed(1)} hPa',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${pressureMmhg.toStringAsFixed(1)} мм рт. ст.',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const Text('Атмосферное давление'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (weather.temperatureC != null)
              WeatherDetailTile(
                icon: Icons.thermostat,
                title: 'Температура',
                value: _formatOptional(weather.temperatureC, '°C'),
              ),
            if (weather.humidity != null) ...[
              const SizedBox(height: 8),
              WeatherDetailTile(
                icon: Icons.water_drop_outlined,
                title: 'Влажность',
                value: _formatOptional(weather.humidity, '%', decimals: 0),
              ),
            ],
            if (weather.windSpeed != null) ...[
              const SizedBox(height: 8),
              WeatherDetailTile(
                icon: Icons.air,
                title: 'Скорость ветра',
                value: _formatOptional(weather.windSpeed, 'м/с'),
              ),
            ],
            if (weather.windDirection != null) ...[
              const SizedBox(height: 8),
              WeatherDetailTile(
                icon: Icons.explore_outlined,
                title: 'Направление ветра',
                value: _formatOptional(weather.windDirection, '°', decimals: 0),
              ),
            ],
            if (weather.precipitation != null) ...[
              const SizedBox(height: 8),
              WeatherDetailTile(
                icon: Icons.water,
                title: 'Осадки',
                value: _formatOptional(weather.precipitation, 'мм/ч'),
              ),
            ],
            if (weather.cloudCover != null) ...[
              const SizedBox(height: 8),
              WeatherDetailTile(
                icon: Icons.cloud_outlined,
                title: 'Облачность',
                value: _formatOptional(weather.cloudCover, '%', decimals: 0),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onOpenGraph,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Открыть график давления'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
            const SizedBox(height: 12),
            Text(
              'Время данных: ${weather.observedAt.toLocal().toString().substring(0, 16)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
