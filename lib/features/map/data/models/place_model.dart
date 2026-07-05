/// Represents any location on Earth resolved via reverse geocoding
/// (Nominatim) — a tapped map point or a search result.
///
/// Not every field is populated for every place: Nominatim only returns
/// the administrative levels that actually exist for that point (e.g. a
/// village in a country with no "state" level will simply omit [state]).
/// The UI must treat every field as optional and hide empty ones rather
/// than showing "N/A" everywhere.
class PlaceModel {
  final double latitude;
  final double longitude;
  final String displayName;

  final String? continent;
  final String? country;
  final String? countryCode;
  final String? state;
  final String? region;
  final String? county;
  final String? district;
  final String? city;
  final String? town;
  final String? village;
  final String? municipality;
  final String? suburb;
  final String? neighbourhood;
  final String? road;
  final String? postcode;

  final String? placeType; // e.g. "city", "mountain", "river", "airport"
  final String? category; // Nominatim "class", e.g. "natural", "amenity"

  const PlaceModel({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    this.continent,
    this.country,
    this.countryCode,
    this.state,
    this.region,
    this.county,
    this.district,
    this.city,
    this.town,
    this.village,
    this.municipality,
    this.suburb,
    this.neighbourhood,
    this.road,
    this.postcode,
    this.placeType,
    this.category,
  });

  factory PlaceModel.fromNominatimJson(Map<String, dynamic> json) {
    final address = (json['address'] as Map?)?.cast<String, dynamic>() ?? {};

    String? s(String key) => address[key] as String?;

    return PlaceModel(
      latitude: double.parse(json['lat'].toString()),
      longitude: double.parse(json['lon'].toString()),
      displayName: json['display_name']?.toString() ?? 'Unknown location',
      country: s('country'),
      countryCode: (s('country_code'))?.toUpperCase(),
      state: s('state') ?? s('state_district'),
      region: s('region'),
      county: s('county'),
      district: s('district') ?? s('city_district'),
      city: s('city'),
      town: s('town'),
      village: s('village') ?? s('hamlet'),
      municipality: s('municipality'),
      suburb: s('suburb'),
      neighbourhood: s('neighbourhood'),
      road: s('road'),
      postcode: s('postcode'),
      placeType: json['type']?.toString(),
      category: json['class']?.toString() ?? json['category']?.toString(),
    );
  }

  /// The most specific human-readable name for this place, used as a
  /// screen/card title (e.g. "Kolkata" rather than the full address).
  String get shortName {
    return village ??
        town ??
        city ??
        municipality ??
        district ??
        state ??
        country ??
        displayName.split(',').first.trim();
  }

  /// Ordered list of (label, value) pairs for every non-null
  /// administrative level, for rendering a hierarchy list in the UI.
  List<MapEntry<String, String>> get hierarchy {
    final entries = <MapEntry<String, String>>[];
    void add(String label, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        entries.add(MapEntry(label, value));
      }
    }

    add('Country', country);
    add('State / Province', state);
    add('Region', region);
    add('County', county);
    add('District', district);
    add('Municipality', municipality);
    add('City', city);
    add('Town', town);
    add('Village', village);
    add('Suburb', suburb);
    add('Neighbourhood', neighbourhood);
    add('Road', road);
    add('Postal Code', postcode);
    return entries;
  }
}
