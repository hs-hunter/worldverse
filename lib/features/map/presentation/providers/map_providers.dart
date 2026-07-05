import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/utils/result.dart';
import '../../data/datasources/geocoding_service.dart';
import '../../data/models/place_model.dart';
import '../../data/repositories/location_repository.dart';

enum MapLayerStyle { streets, dark, light, terrain }

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final geocodingServiceProvider = Provider<GeocodingService>(
  (ref) => GeocodingService(ref.watch(apiClientProvider)),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepository(ref.watch(geocodingServiceProvider)),
);

/// The point currently selected on the map (tapped or from search).
/// Null means nothing has been selected yet.
final selectedPointProvider = StateProvider<LatLng?>((ref) => null);

/// Which basemap style is active.
final mapStyleProvider = StateProvider<MapLayerStyle>((ref) => MapLayerStyle.streets);

/// Resolves [selectedPointProvider] into a full [PlaceModel] via
/// reverse geocoding. Rebuilds automatically whenever the selected
/// point changes.
final resolvedPlaceProvider = FutureProvider.autoDispose<Result<PlaceModel>?>((ref) async {
  final point = ref.watch(selectedPointProvider);
  if (point == null) return null;
  final repo = ref.watch(locationRepositoryProvider);
  return repo.resolvePlace(point.latitude, point.longitude);
});

/// Elevation (meters) for the currently selected point.
final elevationProvider = FutureProvider.autoDispose<double?>((ref) async {
  final point = ref.watch(selectedPointProvider);
  if (point == null) return null;
  final repo = ref.watch(locationRepositoryProvider);
  return repo.getElevation(point.latitude, point.longitude);
});
