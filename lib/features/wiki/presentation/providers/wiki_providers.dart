import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../map/presentation/providers/map_providers.dart';
import '../../data/datasources/wikipedia_service.dart';
import '../../data/models/wiki_model.dart';

final wikipediaServiceProvider = Provider<WikipediaService>(
  (ref) => WikipediaService(ref.watch(apiClientProvider)),
);

/// Wikipedia summary + hero image for the selected place's short name.
final placeSummaryProvider = FutureProvider.autoDispose<WikiSummaryModel?>((ref) async {
  final placeResult = await ref.watch(resolvedPlaceProvider.future);
  final place = placeResult?.when(success: (p) => p, failure: (_) => null);
  if (place == null) return null;
  final service = ref.watch(wikipediaServiceProvider);

  // Try the most specific name first, falling back to broader names if
  // Wikipedia has no article for the exact village/suburb name.
  for (final candidate in [place.shortName, place.city, place.state, place.country]) {
    if (candidate == null) continue;
    final summary = await service.getSummary(candidate);
    if (summary != null && summary.extract.isNotEmpty) return summary;
  }
  return null;
});

/// Nearby Wikipedia articles (landmarks, historical sites, geographic
/// features, attractions) around the selected point.
final nearbyArticlesProvider = FutureProvider.autoDispose<List<WikiSummaryModel>>((ref) async {
  final point = ref.watch(selectedPointProvider);
  if (point == null) return [];
  final service = ref.watch(wikipediaServiceProvider);
  return service.geoSearchNearby(point.latitude, point.longitude);
});

/// Photo gallery for the selected place, sourced from Wikimedia Commons.
final placePhotosProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final placeResult = await ref.watch(resolvedPlaceProvider.future);
  final place = placeResult?.when(success: (p) => p, failure: (_) => null);
  if (place == null) return [];
  final service = ref.watch(wikipediaServiceProvider);
  return service.getCommonsPhotos(place.shortName);
});
