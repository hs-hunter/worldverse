import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/country_model.dart';

class CountryService {
  final ApiClient _client;
  CountryService(this._client);

  /// Fetches full country facts by ISO 3166-1 alpha-2 code (e.g. "IN", "US").
  Future<CountryModel?> getCountryByCode(String isoCode) async {
    final uri = Uri.parse('${ApiConstants.restCountriesBase}/alpha/$isoCode');
    final json = await _client.getJson(uri);

    if (json is List && json.isNotEmpty) {
      return CountryModel.fromJson(json.first as Map<String, dynamic>);
    }
    if (json is Map<String, dynamic>) {
      return CountryModel.fromJson(json);
    }
    return null;
  }

  /// Searches countries by name — used for the "Compare Countries" tool
  /// and country-name search suggestions.
  Future<List<CountryModel>> searchByName(String name) async {
    final uri = Uri.parse('${ApiConstants.restCountriesBase}/name/$name');
    try {
      final json = await _client.getJson(uri);
      if (json is List) {
        return json.map((e) => CountryModel.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
