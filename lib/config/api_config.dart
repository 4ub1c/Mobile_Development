class ApiConfig {
  static const String stormglassApiKey =
      String.fromEnvironment('STORMGLASS_API_KEY');

  static bool get hasStormglassKey => stormglassApiKey.trim().isNotEmpty;
}
