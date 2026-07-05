import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/place_model.dart';

/// Talks to Nominatim (OpenStreetMap) for reverse geocoding and to
/// Open-Elevation for elevation data. Both are free, keyless APIs.
class GeocodingService {
  final ApiClient _client;
  GeocodingService(this._client);

  /// Resolves a lat/lng into a full [PlaceModel] with administrative
  /// hierarchy (country → state → district → city → ...).
  Future<PlaceModel> reverseGeocode(double lat, double lng) async {
    final uri = Uri.parse(ApiConstants.nominatimReverse).replace(queryParameters: {
      'lat': lat.toString(),
      'lon': lng.toString(),
      'format': 'jsonv2',
      'addressdetails': '1',
      'zoom': '18',
      'accept-language': 'en',
    });

    final json = await _client.getJson(
      uri,
      headers: {'User-Agent': ApiConstants.nominatimUserAgent},
    );

    if (json == null || json is! Map<String, dynamic>) {
      // Fall back to a minimal place if Nominatim has no data for this
      // point (e.g. open ocean).
      return PlaceModel(
        latitude: lat,
        longitude: lng,
        displayName: 'Open water / Unnamed location',
      );
    }

    return PlaceModel.fromNominatimJson(json);
  }

  /// Returns elevation in meters above sea level, or null if unavailable.
  Future<double?> getElevation(double lat, double lng) async {
    final uri = Uri.parse(ApiConstants.openElevation)
        .replace(queryParameters: {'locations': '$lat,$lng'});

    try {
      final json = await _client.getJson(uri);
      final results = json?['results'] as List?;
      if (results == null || results.isEmpty) return null;
      final elevation = results.first['elevation'];
      return elevation == null ? null : double.tryParse(elevation.toString());
    } catch (_) {
      // Elevation is a nice-to-have; never block the place view on it.
      return null;
    }
  }
}
