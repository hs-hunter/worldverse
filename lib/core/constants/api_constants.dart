/// Central registry of every external API endpoint WorldVerse talks to.
///
/// IMPORTANT — read this before shipping:
/// The services below (Nominatim, Open-Meteo, REST Countries, Wikipedia,
/// Wikimedia Commons) are FREE and require NO API key, which is why this
/// build works out of the box with zero configuration.
///
/// If you later obtain commercial keys (Google Maps/Places, OpenWeather,
/// Unsplash, Mapbox), you can add them in [ApiKeys] and swap the relevant
/// data source implementation — the repository interfaces are already
/// designed so a new data source is a drop-in replacement. See
/// SETUP_GUIDE.md, section "Upgrading to Google Places / Google Maps".
class ApiConstants {
  ApiConstants._();

  // --- Nominatim (OpenStreetMap) — search + reverse geocoding. No key. ---
  static const String nominatimBase = 'https://nominatim.openstreetmap.org';
  static const String nominatimSearch = '$nominatimBase/search';
  static const String nominatimReverse = '$nominatimBase/reverse';

  // Nominatim's usage policy requires a descriptive User-Agent identifying
  // the application (not a browser UA string). Replace with your real
  // app name + contact email before publishing, per OSM's policy.
  static const String nominatimUserAgent = 'WorldVerseApp/1.0 (contact@worldverse.app)';

  // --- Open-Meteo — weather + air quality. No key. ---
  static const String openMeteoForecast = 'https://api.open-meteo.com/v1/forecast';
  static const String openMeteoAirQuality = 'https://air-quality-api.open-meteo.com/v1/air-quality';

  // --- Open-Elevation — elevation lookup. No key. ---
  static const String openElevation = 'https://api.open-elevation.com/api/v1/lookup';

  // --- REST Countries — country facts, flags, currency, languages. No key. ---
  static const String restCountriesBase = 'https://restcountries.com/v3.1';

  // --- Wikipedia REST API — summaries. No key. ---
  static const String wikipediaSummary = 'https://en.wikipedia.org/api/rest_v1/page/summary';
  static const String wikipediaGeosearch = 'https://en.wikipedia.org/w/api.php';

  // --- Wikimedia Commons — public domain / CC photos. No key. ---
  static const String commonsApi = 'https://commons.wikimedia.org/w/api.php';

  // --- OpenStreetMap tile server (map background). No key required for
  // light/moderate personal use; see SETUP_GUIDE.md for production tile
  // hosting recommendations (e.g. self-hosted tiles or a paid tile
  // provider once traffic grows). ---
  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmDarkTileUrl =
      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
  static const String osmLightTileUrl =
      'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';

  // OpenTopoMap — free terrain/topographic tiles, no key. Please respect
  // their fair-use policy in production (self-host tiles at scale).
  static const String osmTerrainTileUrl = 'https://{s}.tile.opentopomap.org/{z}/{x}/{y}.png';
}

/// Optional commercial API keys. All nullable — every feature in this
/// app functions fully with these left blank, using the free services
/// above instead. Fill these in only if you upgrade to paid providers.
class ApiKeys {
  ApiKeys._();

  static const String? googleMaps = null;
  static const String? googlePlaces = null;
  static const String? openWeatherMap = null;
  static const String? unsplash = null;
  static const String? mapbox = null;
}
