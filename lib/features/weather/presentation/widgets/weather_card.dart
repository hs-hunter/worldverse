import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../providers/weather_providers.dart';

class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(currentWeatherProvider);

    return weatherAsync.when(
      loading: () => const GlassCard(
        padding: EdgeInsets.all(20),
        child: SizedBox(height: 80, child: LoadingIndicator()),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (weather) {
        if (weather == null) return const SizedBox.shrink();
        return GlassCard(
          child: Row(
            children: [
              Icon(_iconFor(weather.weatherCode), size: 44, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${weather.temperatureC.round()}°C · ${weather.condition}',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Feels like ${weather.feelsLikeC.round()}°C · Humidity ${weather.humidity}% · Wind ${weather.windSpeedKph.round()} km/h'
                      '${weather.aqi != null ? ' · AQI ${weather.aqi!.round()}' : ''}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (weather.sunrise != null && weather.sunset != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '🌅 ${_formatTime(weather.sunrise!)}   🌇 ${_formatTime(weather.sunset!)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      return '$hour:${dt.minute.toString().padLeft(2, '0')} $period';
    } catch (_) {
      return iso;
    }
  }

  IconData _iconFor(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.wb_cloudy_rounded;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 51 && code <= 67) return Icons.grain_rounded;
    if (code >= 71 && code <= 86) return Icons.ac_unit_rounded;
    if (code >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_rounded;
  }
}
