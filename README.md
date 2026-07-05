# WorldVerse — The Entire World In Your Hands

A Flutter app: tap or search any location on Earth and get its administrative
hierarchy, live weather, country facts, real photos, and nearby landmarks —
all fetched live, with **zero API keys required**.

## What's real in this build

Every data call in this project hits a live, free, keyless API:

| Feature | Source | Key required? |
|---|---|---|
| Map tiles | OpenStreetMap / CARTO / OpenTopoMap | No |
| Tap-to-identify, search, address hierarchy | Nominatim (OpenStreetMap) | No |
| Weather, sunrise/sunset, air quality | Open-Meteo | No |
| Elevation | Open-Elevation | No |
| Country facts, flags, currency, languages | REST Countries | No |
| Place summaries & nearby landmarks | Wikipedia | No |
| Photo gallery | Wikimedia Commons | No |
| Favorites, settings, search history | Hive (on-device) | N/A |

There is **no mock data and no hardcoded content** — if an API has nothing
for a given point (e.g. the middle of the ocean), the UI shows an honest
empty/fallback state instead of fabricating data.

## What this build intentionally does NOT include (and why)

The original spec asked for Google Maps/Places, Google Directions, Unsplash,
NASA layers, real-time traffic/flight/marine layers, and ~30+ settings. Those
either require paid commercial API keys you don't currently have, or aren't
backed by any real free API. Rather than stub them with fake data, this build:

- Uses **OpenStreetMap + flutter_map** instead of the Google Maps SDK (free, no key).
- Uses **"Directions" / "Open in Maps"** buttons that hand off to Google Maps
  via URL (works with zero setup, no billing).
- Ships a **working settings screen** (theme, units, motion, location,
  notifications, cache) rather than a padded list of no-op toggles.
- Documents exactly how to upgrade to Google Places/Maps, OpenWeather,
  Unsplash, etc. later — see `SETUP_GUIDE.md`.

## Architecture

Clean, feature-first architecture:

```
lib/
  core/            # theme, network client, shared widgets, constants
  features/
    map/           # OSM map, tap-to-identify, place bottom sheet
    search/        # Nominatim autocomplete search
    weather/       # Open-Meteo current conditions
    country/       # REST Countries facts
    wiki/          # Wikipedia summaries + nearby landmarks + photo gallery
    favorites/     # Hive-persisted bookmarks
    settings/      # Theme, units, and preference toggles
    home/          # Landing screen
    about/ donate/ contact/
```

Each feature follows `data/ (models, datasources, repositories)` →
`presentation/ (providers, screens, widgets)`. State management is
**Riverpod**. Local storage is **Hive**.

## Getting started

```bash
cd worldverse
flutter create .        # generates android/, ios/, web/, etc. for your machine
flutter pub get
flutter run
```

See `SETUP_GUIDE.md` for full setup, platform notes, and how to upgrade to
paid APIs later.
