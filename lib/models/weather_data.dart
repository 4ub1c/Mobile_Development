class WeatherData {
  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final double pressureHpa;
  final double? temperatureC;
  final double? humidity;
  final double? windSpeed;
  final double? windDirection;
  final double? precipitation;
  final double? cloudCover;
  final DateTime observedAt;

  const WeatherData({
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.pressureHpa,
    required this.temperatureC,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.precipitation,
    required this.cloudCover,
    required this.observedAt,
  });

  factory WeatherData.fromStormglass({
    required Map<String, dynamic> location,
    required Map<String, dynamic> hour,
  }) {
    final pressure = _readParameter(hour['pressure']);
    if (pressure == null || pressure <= 0) {
      throw const FormatException(
        'Stormglass не вернул значение атмосферного давления.',
      );
    }

    return WeatherData(
      city: location['name']?.toString() ?? 'Неизвестный город',
      country: location['country']?.toString() ?? '',
      latitude: _asDouble(location['latitude']) ?? 0,
      longitude: _asDouble(location['longitude']) ?? 0,
      pressureHpa: pressure,
      temperatureC: _readParameter(hour['airTemperature']),
      humidity: _readParameter(hour['humidity']),
      windSpeed: _readParameter(hour['windSpeed']),
      windDirection: _readParameter(hour['windDirection']),
      precipitation: _readParameter(hour['precipitation']),
      cloudCover: _readParameter(hour['cloudCover']),
      observedAt: DateTime.tryParse(hour['time']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  factory WeatherData.fromMap(Map<dynamic, dynamic> map) {
    return WeatherData(
      city: map['city']?.toString() ?? '',
      country: map['country']?.toString() ?? '',
      latitude: _asDouble(map['latitude']) ?? 0,
      longitude: _asDouble(map['longitude']) ?? 0,
      pressureHpa: _asDouble(map['pressureHpa']) ?? 0,
      temperatureC: _asDouble(map['temperatureC']),
      humidity: _asDouble(map['humidity']),
      windSpeed: _asDouble(map['windSpeed']),
      windDirection: _asDouble(map['windDirection']),
      precipitation: _asDouble(map['precipitation']),
      cloudCover: _asDouble(map['cloudCover']),
      observedAt: DateTime.tryParse(map['observedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'city': city,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'pressureHpa': pressureHpa,
        'temperatureC': temperatureC,
        'humidity': humidity,
        'windSpeed': windSpeed,
        'windDirection': windDirection,
        'precipitation': precipitation,
        'cloudCover': cloudCover,
        'observedAt': observedAt.toIso8601String(),
      };

  static double? _readParameter(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is Map) {
      final preferred = raw['sg'];
      if (preferred is num) return preferred.toDouble();
      for (final value in raw.values) {
        if (value is num) return value.toDouble();
      }
    }
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
