import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'cubit/history_cubit.dart';
import 'cubit/weather_cubit.dart';
import 'screens/api_key_screen.dart';
import 'screens/weather_screen.dart';
import 'services/weather_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final weatherHistoryBox = await Hive.openBox<Map>('weather_pressure_history');
  final calculationHistoryBox =
      await Hive.openBox<Map>('pressure_conversion_history');

  runApp(
    WeatherApp(
      weatherHistoryBox: weatherHistoryBox,
      calculationHistoryBox: calculationHistoryBox,
    ),
  );
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({
    super.key,
    required this.weatherHistoryBox,
    required this.calculationHistoryBox,
  });

  final Box<Map> weatherHistoryBox;
  final Box<Map> calculationHistoryBox;

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  String? _apiKey;

  void _acceptApiKey(String apiKey) {
    setState(() => _apiKey = apiKey);
  }

  void _changeApiKey() {
    setState(() => _apiKey = null);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2878A8),
    );

    final Widget home;
    if (_apiKey == null) {
      home = ApiKeyScreen(onContinue: _acceptApiKey);
    } else {
      home = MultiBlocProvider(
        providers: [
          BlocProvider<WeatherCubit>(
            create: (_) => WeatherCubit(
              WeatherApiService(apiKey: _apiKey!),
              widget.weatherHistoryBox,
            ),
          ),
          BlocProvider<HistoryCubit>(
            create: (_) => HistoryCubit(
              widget.weatherHistoryBox,
              widget.calculationHistoryBox,
            ),
          ),
        ],
        child: WeatherScreen(onChangeApiKey: _changeApiKey),
      );
    }

    return MaterialApp(
      key: ValueKey<bool>(_apiKey == null),
      title: 'Лабораторка 7. Погода и атмосферное давление',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF5F8FA),
        appBarTheme: const AppBarTheme(centerTitle: false),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD8E1E8)),
          ),
        ),
      ),
      home: home,
    );
  }
}
