import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/weather_model.dart';

class WeatherService {
  final ApiClient _client;
  WeatherService(this._client);

  Future<WeatherModel> getCurrentWeather(double lat, double lng) async {
    final weatherUri = Uri.parse(ApiConstants.openMeteoForecast).replace(queryParameters: {
      'latitude': lat.toString(),
      'longitude': lng.toString(),
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,wind_speed_10m,weather_code',
      'daily': 'sunrise,sunset',
      'timezone': 'auto',
    });

    final weatherJson = await _client.getJson(weatherUri) as Map<String, dynamic>;

    double? aqi;
    try {
      final aqiUri = Uri.parse(ApiConstants.openMeteoAirQuality).replace(queryParameters: {
        'latitude': lat.toString(),
        'longitude': lng.toString(),
        'current': 'us_aqi',
      });
      final aqiJson = await _client.getJson(aqiUri) as Map<String, dynamic>?;
      aqi = (aqiJson?['current']?['us_aqi'] as num?)?.toDouble();
    } catch (_) {
      // Air quality is supplementary — never fail the whole weather card.
      aqi = null;
    }

    return WeatherModel.fromOpenMeteo(weatherJson, aqi: aqi);
  }
}
