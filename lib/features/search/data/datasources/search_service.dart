import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../map/data/models/place_model.dart';

class SearchResultItem {
  final String label;
  final PlaceModel place;
  const SearchResultItem({required this.label, required this.place});
}

class SearchService {
  final ApiClient _client;
  SearchService(this._client);

  /// Free-text search across the whole planet: countries, states, cities,
  /// villages, landmarks, mountains, rivers, airports, and more —
  /// anything indexed by OpenStreetMap.
  Future<List<SearchResultItem>> search(String query, {int limit = 15}) async {
    if (query.trim().length < 2) return [];

    final uri = Uri.parse(ApiConstants.nominatimSearch).replace(queryParameters: {
      'q': query,
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': limit.toString(),
      'accept-language': 'en',
    });

    final json = await _client.getJson(
      uri,
      headers: {'User-Agent': ApiConstants.nominatimUserAgent},
    );

    if (json is! List) return [];

    return json.map<SearchResultItem>((raw) {
      final map = raw as Map<String, dynamic>;
      final place = PlaceModel.fromNominatimJson(map);
      return SearchResultItem(label: map['display_name']?.toString() ?? place.shortName, place: place);
    }).toList();
  }
}
