/// Country-level facts sourced from REST Countries (no API key required).
class CountryModel {
  final String name;
  final String officialName;
  final String flagPng;
  final String flagEmoji;
  final String? coatOfArmsPng;
  final String? capital;
  final int? population;
  final double? areaSqKm;
  final List<String> currencies;
  final List<String> languages;
  final String? region;
  final String? subregion;
  final List<String> timezones;
  final bool? unMember;
  final String? governmentGoogleMapsUrl;

  const CountryModel({
    required this.name,
    required this.officialName,
    required this.flagPng,
    required this.flagEmoji,
    this.coatOfArmsPng,
    this.capital,
    this.population,
    this.areaSqKm,
    this.currencies = const [],
    this.languages = const [],
    this.region,
    this.subregion,
    this.timezones = const [],
    this.unMember,
    this.governmentGoogleMapsUrl,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    final nameObj = json['name'] as Map<String, dynamic>? ?? {};
    final currenciesObj = json['currencies'] as Map<String, dynamic>? ?? {};
    final languagesObj = json['languages'] as Map<String, dynamic>? ?? {};
    final capitalList = json['capital'] as List?;
    final coatOfArms = json['coatOfArms'] as Map<String, dynamic>?;
    final maps = json['maps'] as Map<String, dynamic>?;

    return CountryModel(
      name: nameObj['common']?.toString() ?? 'Unknown',
      officialName: nameObj['official']?.toString() ?? '',
      flagPng: json['flags']?['png']?.toString() ?? '',
      flagEmoji: json['flag']?.toString() ?? '',
      coatOfArmsPng: coatOfArms?['png']?.toString(),
      capital: capitalList != null && capitalList.isNotEmpty ? capitalList.first.toString() : null,
      population: (json['population'] as num?)?.toInt(),
      areaSqKm: (json['area'] as num?)?.toDouble(),
      currencies: currenciesObj.values
          .map((c) => '${c['name']} (${c['symbol'] ?? ''})'.trim())
          .toList(),
      languages: languagesObj.values.map((v) => v.toString()).toList(),
      region: json['region']?.toString(),
      subregion: json['subregion']?.toString(),
      timezones: (json['timezones'] as List?)?.map((t) => t.toString()).toList() ?? [],
      unMember: json['unMember'] as bool?,
      governmentGoogleMapsUrl: maps?['googleMaps']?.toString(),
    );
  }
}
