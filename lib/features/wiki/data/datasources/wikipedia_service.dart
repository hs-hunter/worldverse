import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/wiki_model.dart';

class WikipediaService {
  final ApiClient _client;
  WikipediaService(this._client);

  /// Gets the Wikipedia summary (extract + thumbnail) for an exact title,
  /// e.g. "Kolkata" or "Mount Everest".
  Future<WikiSummaryModel?> getSummary(String title) async {
    final uri = Uri.parse('${ApiConstants.wikipediaSummary}/${Uri.encodeComponent(title)}');
    try {
      final json = await _client.getJson(uri);
      if (json is Map<String, dynamic>) return WikiSummaryModel.fromJson(json);
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Finds Wikipedia articles geographically near a coordinate — this is
  /// how we surface "nearby landmarks / attractions / historical sites"
  /// with zero API key, using Wikipedia's built-in geosearch.
  Future<List<WikiSummaryModel>> geoSearchNearby(double lat, double lng, {int radiusMeters = 10000, int limit = 20}) async {
    final searchUri = Uri.parse(ApiConstants.wikipediaGeosearch).replace(queryParameters: {
      'action': 'query',
      'list': 'geosearch',
      'gscoord': '$lat|$lng',
      'gsradius': radiusMeters.toString(),
      'gslimit': limit.toString(),
      'format': 'json',
    });

    try {
      final json = await _client.getJson(searchUri) as Map<String, dynamic>?;
      final results = (json?['query']?['geosearch'] as List?) ?? [];
      final titles = results.map((r) => r['title'].toString()).toList();

      // Fetch summaries concurrently for each nearby title.
      final summaries = await Future.wait(titles.map((t) => getSummary(t)));
      return summaries.whereType<WikiSummaryModel>().toList();
    } catch (_) {
      return [];
    }
  }

  /// Pulls a gallery of real photographs from Wikimedia Commons for a
  /// place name — used to populate the "10-30 high quality photos"
  /// gallery without needing Google Photos / Unsplash keys.
  Future<List<String>> getCommonsPhotos(String query, {int limit = 24}) async {
    final uri = Uri.parse(ApiConstants.commonsApi).replace(queryParameters: {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': 'filetype:bitmap $query',
      'gsrnamespace': '6',
      'gsrlimit': limit.toString(),
      'prop': 'imageinfo',
      'iiprop': 'url',
      'iiurlwidth': '800',
      'format': 'json',
    });

    try {
      final json = await _client.getJson(uri) as Map<String, dynamic>?;
      final pages = json?['query']?['pages'] as Map<String, dynamic>?;
      if (pages == null) return [];

      final urls = <String>[];
      for (final page in pages.values) {
        final imageInfo = (page['imageinfo'] as List?)?.firstOrNull;
        final url = imageInfo?['thumburl'] ?? imageInfo?['url'];
        if (url != null) urls.add(url.toString());
      }
      return urls;
    } catch (_) {
      return [];
    }
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
