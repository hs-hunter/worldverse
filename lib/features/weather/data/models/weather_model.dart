/// Live weather + air quality snapshot for a coordinate, sourced from
/// Open-Meteo (no API key required).
class WeatherModel {
  final double temperatureC;
  final double feelsLikeC;
  final int humidity;
  final double windSpeedKph;
  final int weatherCode;
  final String condition;
  final String? sunrise;
  final String? sunset;
  final String timezone;
  final double? aqi; // US AQI, if available

  const WeatherModel({
    required this.temperatureC,
    required this.feelsLikeC,
    required this.humidity,
    required this.windSpeedKph,
    required this.weatherCode,
    required this.condition,
    required this.timezone,
    this.sunrise,
    this.sunset,
    this.aqi,
  });

  factory WeatherModel.fromOpenMeteo(Map<String, dynamic> json, {double? aqi}) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    final daily = json['daily'] as Map<String, dynamic>?;

    final code = (current['weather_code'] as num?)?.toInt() ?? 0;

    return WeatherModel(
      temperatureC: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      feelsLikeC: (current['apparent_temperature'] as num?)?.toDouble() ?? 0,
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windSpeedKph: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      weatherCode: code,
      condition: _describeWeatherCode(code),
      timezone: json['timezone']?.toString() ?? 'UTC',
      sunrise: (daily?['sunrise'] as List?)?.isNotEmpty == true
          ? daily!['sunrise'][0].toString()
          : null,
      sunset: (daily?['sunset'] as List?)?.isNotEmpty == true
          ? daily!['sunset'][0].toString()
          : null,
      aqi: aqi,
    );
  }

  /// Maps WMO weather codes (used by Open-Meteo) to human-readable text.
  static String _describeWeatherCode(int code) {
    const map = {
      0: 'Clear sky',
      1: 'Mainly clear',
      2: 'Partly cloudy',
      3: 'Overcast',
      45: 'Fog',
      48: 'Depositing rime fog',
      51: 'Light drizzle',
      53: 'Moderate drizzle',
      55: 'Dense drizzle',
      61: 'Slight rain',
      63: 'Moderate rain',
      65: 'Heavy rain',
      66: 'Freezing rain',
      71: 'Slight snow',
      73: 'Moderate snow',
      75: 'Heavy snow',
      77: 'Snow grains',
      80: 'Slight rain showers',
      81: 'Moderate rain showers',
      82: 'Violent rain showers',
      85: 'Slight snow showers',
      86: 'Heavy snow showers',
      95: 'Thunderstorm',
      96: 'Thunderstorm with hail',
      99: 'Severe thunderstorm with hail',
    };
    return map[code] ?? 'Unknown';
  }
}
