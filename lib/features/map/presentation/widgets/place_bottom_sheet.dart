import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../country/presentation/providers/country_providers.dart';
import '../../../country/presentation/widgets/country_info_card.dart';
import '../../../favorites/data/models/favorite_place_model.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import '../../../weather/presentation/widgets/weather_card.dart';
import '../../../wiki/presentation/providers/wiki_providers.dart';
import '../../../wiki/presentation/widgets/photo_gallery.dart';
import '../../../wiki/presentation/widgets/wiki_card.dart';
import '../../data/models/place_model.dart';
import '../providers/map_providers.dart';

class PlaceBottomSheet extends ConsumerWidget {
  const PlaceBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeResultAsync = ref.watch(resolvedPlaceProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.2,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: placeResultAsync.when(
              loading: () => const LoadingIndicator(label: 'Locating this place…'),
              error: (e, _) => ErrorView(message: '$e'),
              data: (result) {
                if (result == null) return const SizedBox.shrink();
                return result.when(
                  failure: (message) => ErrorView(message: message),
                  success: (place) => _PlaceContent(place: place, scrollController: scrollController),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _PlaceContent extends ConsumerWidget {
  final PlaceModel place;
  final ScrollController scrollController;
  const _PlaceContent({required this.place, required this.scrollController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elevationAsync = ref.watch(elevationProvider);
    final countryAsync = ref.watch(currentCountryProvider);
    final nearbyAsync = ref.watch(nearbyArticlesProvider);
    final isFav = ref.watch(isFavoriteProvider((lat: place.latitude, lng: place.longitude)));

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const SizedBox(height: 16),

        // Title + favorite + actions
        Row(
          children: [
            Expanded(
              child: Text(place.shortName, style: Theme.of(context).textTheme.displayMedium),
            ),
            IconButton(
              icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: Colors.redAccent),
              onPressed: () {
                ref.read(favoritesRepositoryProvider).toggle(
                      FavoritePlaceModel(
                        id: '${place.latitude.toStringAsFixed(5)},${place.longitude.toStringAsFixed(5)}',
                        name: place.shortName,
                        latitude: place.latitude,
                        longitude: place.longitude,
                        countryCode: place.countryCode,
                        savedAt: DateTime.now(),
                      ),
                    );
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_rounded),
              onPressed: () => Share.share(
                '${place.shortName}\nhttps://www.google.com/maps?q=${place.latitude},${place.longitude}',
              ),
            ),
          ],
        ),
        Text(place.displayName, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),

        // Coordinates + elevation
        GlassCard(
          child: Row(
            children: [
              Expanded(child: _stat(context, 'Latitude', place.latitude.toStringAsFixed(5))),
              Expanded(child: _stat(context, 'Longitude', place.longitude.toStringAsFixed(5))),
              Expanded(
                child: elevationAsync.when(
                  data: (e) => _stat(context, 'Elevation', e != null ? '${e.round()} m' : '—'),
                  loading: () => _stat(context, 'Elevation', '…'),
                  error: (_, __) => _stat(context, 'Elevation', '—'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Action row: navigate, open in maps, copy coords
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _openInMaps(place),
                icon: const Icon(Icons.directions_rounded),
                label: const Text('Directions'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openInMaps(place, mode: 'search'),
                icon: const Icon(Icons.map_rounded),
                label: const Text('Open in Maps'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        const PhotoGallery(),
        const SizedBox(height: 16),

        const WeatherCard(),
        const SizedBox(height: 12),

        const WikiCard(),
        const SizedBox(height: 12),

        countryAsync.when(
          data: (country) => country == null ? const SizedBox.shrink() : CountryInfoCard(country: country),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),

        // Administrative hierarchy
        if (place.hierarchy.isNotEmpty)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Location Hierarchy', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                ...place.hierarchy.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(width: 130, child: Text(e.key, style: Theme.of(context).textTheme.bodyMedium)),
                        Expanded(child: Text(e.value, style: Theme.of(context).textTheme.bodyLarge)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),

        // Nearby landmarks / attractions / geographic features
        nearbyAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (articles) {
            if (articles.isEmpty) return const SizedBox.shrink();
            return GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nearby Places of Interest', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  ...articles.take(10).map(
                        (a) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.place_outlined),
                          title: Text(a.title),
                          subtitle: Text(
                            a.extract,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: a.pageUrl != null
                              ? () => launchUrl(Uri.parse(a.pageUrl!), mode: LaunchMode.externalApplication)
                              : null,
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }

  void _openInMaps(PlaceModel place, {String mode = 'directions'}) {
    final uri = mode == 'directions'
        ? Uri.parse(
            'https://www.google.com/maps/dir/?api=1&destination=${place.latitude},${place.longitude}')
        : Uri.parse('https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}');
    launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
