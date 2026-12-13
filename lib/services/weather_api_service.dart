import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_data.dart';

class WeatherApiService {
  WeatherApiService({
    required this.apiKey,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  Future<WeatherData> fetchWeather(String city) async {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) {
      throw Exception('Введите название города.');
    }
    if (apiKey.trim().isEmpty) {
      throw Exception('Введите API-ключ Stormglass на стартовом экране.');
    }

    final geocodingUri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': normalizedCity,
        'count': '1',
        'language': 'ru',
        'format': 'json',
      },
    );

    final locationJson = await _getJson(geocodingUri);
    final results = locationJson['results'];
    if (results is! List || results.isEmpty) {
      throw Exception('Город "$normalizedCity" не найден. Проверьте название.');
    }

    final location = Map<String, dynamic>.from(results.first as Map);
    final latitude = (location['latitude'] as num).toDouble();
    final longitude = (location['longitude'] as num).toDouble();
    final now = DateTime.now().toUtc();
    final start = DateTime.utc(now.year, now.month, now.day, now.hour);
    final end = start.add(const Duration(hours: 6));

    final stormglassUri = Uri.https(
      'api.stormglass.io',
      '/v2/weather/point',
      {
        'lat': latitude.toString(),
        'lng': longitude.toString(),
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'source': 'sg',
        'params':
            'pressure,airTemperature,humidity,windSpeed,windDirection,precipitation,cloudCover',
      },
    );

    final stormglassJson = await _getJson(
      stormglassUri,
      headers: {'Authorization': apiKey.trim()},
      isStormglass: true,
    );

    final rawHours = stormglassJson['hours'];
    if (rawHours is! List || rawHours.isEmpty) {
      throw Exception('Stormglass не вернул почасовые погодные данные.');
    }

    final hours = rawHours.whereType<Map>().map(
      (item) => Map<String, dynamic>.from(item),
    );
    final candidates = hours.toList();
    if (candidates.isEmpty) {
      throw Exception('Ответ Stormglass содержит данные в неизвестном формате.');
    }

    candidates.sort((a, b) {
      final dateA = DateTime.tryParse(a['time']?.toString() ?? '') ?? start;
      final dateB = DateTime.tryParse(b['time']?.toString() ?? '') ?? start;
      final differenceA = dateA.difference(now).inSeconds.abs();
      final differenceB = dateB.difference(now).inSeconds.abs();
      return differenceA.compareTo(differenceB);
    });

    return WeatherData.fromStormglass(
      location: location,
      hour: candidates.first,
    );
  }

  Future<Map<String, dynamic>> _getJson(
    Uri uri, {
    Map<String, String>? headers,
    bool isStormglass = false,
  }) async {
    final response = await _client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      if (isStormglass) {
        switch (response.statusCode) {
          case 401:
          case 403:
            throw Exception(
              'Stormglass отклонил API-ключ. Проверьте правильность введённого ключа.',
            );
          case 402:
            throw Exception(
              'Исчерпан дневной лимит Stormglass. Бесплатный тариф допускает '
              '10 запросов в сутки. Повторите попытку после обновления лимита.',
            );
          case 422:
            throw Exception(
              'Stormglass не принял параметры запроса. Проверьте координаты и параметры.',
            );
        }
      }
      throw Exception('Ошибка сервера: HTTP ${response.statusCode}.');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) {
      throw Exception('Сервер вернул данные в неожиданном формате.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  void dispose() => _client.close();
}
