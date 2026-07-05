import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../map/presentation/providers/map_providers.dart';
import '../../data/datasources/weather_service.dart';
import '../../data/models/weather_model.dart';

final weatherServiceProvider = Provider<WeatherService>(
  (ref) => WeatherService(ref.watch(apiClientProvider)),
);

final currentWeatherProvider = FutureProvider.autoDispose<WeatherModel?>((ref) async {
  final point = ref.watch(selectedPointProvider);
  if (point == null) return null;
  final service = ref.watch(weatherServiceProvider);
  return service.getCurrentWeather(point.latitude, point.longitude);
});
