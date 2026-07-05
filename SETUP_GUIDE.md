# WorldVerse — Setup & Deployment Guide

## 1. Prerequisites

- Flutter SDK (stable channel), 3.22+
- Android Studio (for Android) and/or Xcode (for iOS/macOS), if targeting those platforms
- A code editor (VS Code recommended)

## 2. First-time setup

This repo ships only the `lib/`, `pubspec.yaml`, and test source — not the
generated native platform folders (`android/`, `ios/`, `windows/`, `macos/`,
`linux/`, `web/`), since those are machine/SDK-specific and Flutter
regenerates them automatically.

```bash
cd worldverse
flutter create .        # generates all platform folders in place
flutter pub get
flutter run              # pick a device/emulator
```

No `.env` file or API key setup is required — every network call in this
build uses free, keyless APIs (see README.md for the full list).

## 3. Running tests

```bash
flutter test
```

## 4. Upgrading to Google Maps / Google Places (optional)

The app currently uses OpenStreetMap via `flutter_map`, which is free and
keyless. If you later obtain a Google Maps Platform key and want the native
Google Maps SDK instead:

1. Add `google_maps_flutter` to `pubspec.yaml`.
2. Put your key in `lib/core/constants/api_constants.dart` under `ApiKeys.googleMaps`.
3. Add the key to `android/app/src/main/AndroidManifest.xml` (`com.google.android.geo.API_KEY`
   meta-data tag) and `ios/Runner/AppDelegate.swift` per the `google_maps_flutter` docs.
4. Replace `FlutterMap`/`TileLayer` in `lib/features/map/presentation/screens/map_screen.dart`
   with `GoogleMap`. The rest of the app (place resolution, weather, country
   facts, photos) is provider-based and does **not** need to change — only
   the map widget itself swaps out.
5. For richer "nearby" categories (hospitals, ATMs, restaurants, etc. as
   structured POIs instead of Wikipedia geosearch results), add
   `google_places_flutter` or call the Places API directly from a new
   `PlacesService`, following the same pattern as `WikipediaService`.

## 5. Upgrading weather to OpenWeather (optional)

Open-Meteo (used now) is free forever and needs no key. If you prefer
OpenWeather for its longer-range forecasts, create
`lib/features/weather/data/datasources/openweather_service.dart`
implementing the same shape as `WeatherService.getCurrentWeather`, put your
key in `ApiKeys.openWeatherMap`, and swap the provider in
`weather_providers.dart`.

## 6. Nominatim usage policy — read before scaling up

Nominatim's public instance is rate-limited to **1 request/second** and
requires a descriptive `User-Agent` (already set in `ApiConstants.nominatimUserAgent`
— update it with your real app name and contact email). For production
traffic beyond light personal use, either:
- Self-host a Nominatim instance, or
- Use a commercial geocoding provider (Google Geocoding, Mapbox, LocationIQ).

## 7. Building release binaries

```bash
# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS (requires macOS + Xcode + Apple Developer account)
flutter build ipa --release

# Windows / macOS / Linux desktop
flutter build windows --release
flutter build macos --release
flutter build linux --release

# Web
flutter build web --release
```

## 8. Play Store publishing checklist

1. Set your unique application ID in `android/app/build.gradle` (`applicationId`).
2. Generate a signing keystore: `keytool -genkey -v -keystore ~/worldverse-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias worldverse`.
3. Configure signing in `android/app/build.gradle` and `android/key.properties` (do not commit this file).
4. Update `android/app/src/main/AndroidManifest.xml`: app label, permissions (only `INTERNET` and, if you enable auto-location, `ACCESS_FINE_LOCATION`/`ACCESS_COARSE_LOCATION`).
5. Add a real app icon (replace `assets/icons/`) and run `flutter_launcher_icons` or set icons manually per platform.
6. `flutter build appbundle --release` and upload the `.aab` to the Play Console.
7. Fill out the Play Console data-safety form honestly: this app does not collect personal data by default (analytics toggle in Settings is off by default); location is only used locally to center the map if the user enables it.

## 9. App Store publishing checklist

1. Set your Bundle Identifier in Xcode (`ios/Runner.xcworkspace`).
2. Configure signing with your Apple Developer account.
3. Update `ios/Runner/Info.plist`: `NSLocationWhenInUseUsageDescription` if you enable auto-location, app display name, icons.
4. `flutter build ipa --release`, then upload via Xcode Organizer or Transporter.
5. Complete App Privacy details in App Store Connect — same honest disclosure as above.

## 10. Known limitations to disclose to users/reviewers

- Nearby POIs (landmarks, historical sites) are sourced from Wikipedia's
  geosearch, not a dedicated places database — coverage is excellent for
  well-known landmarks but sparser for small businesses (no restaurants,
  ATMs, or pharmacies as a Places API would return). Point 4 above shows how
  to add Google Places for that category of data.
- Map tiles come from public OpenStreetMap/CARTO/OpenTopoMap servers, which
  are suitable for development and light production use but should be
  replaced with a paid tile provider or self-hosted tiles if you expect
  significant traffic.
- Donate/Contact screens contain placeholder handles/links — replace them
  with your real payment and social links before publishing.
