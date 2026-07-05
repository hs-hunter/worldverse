import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../providers/map_providers.dart';
import '../widgets/place_bottom_sheet.dart';
import '../../../search/presentation/screens/search_screen.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // If a point was already selected (e.g. via search), open the sheet
    // for it as soon as this screen mounts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final point = ref.read(selectedPointProvider);
      if (point != null) {
        _mapController.move(point, 10);
        _openPlaceSheet();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedPoint = ref.watch(selectedPointProvider);
    final mapStyle = ref.watch(mapStyleProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: selectedPoint ?? const LatLng(20.5937, 78.9629), // India-ish default
              initialZoom: selectedPoint != null ? 10 : 3,
              minZoom: 2,
              maxZoom: 19,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
              onTap: (tapPosition, point) {
                ref.read(selectedPointProvider.notifier).state = point;
                _openPlaceSheet();
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrlFor(mapStyle, isDark),
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.worldverse.app',
                maxZoom: 19,
              ),
              if (selectedPoint != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: selectedPoint,
                      width: 44,
                      height: 44,
                      child: const Icon(Icons.location_on_rounded, size: 44, color: Colors.redAccent),
                    ),
                  ],
                ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),

          // Top search bar overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _circleButton(
                    icon: Icons.menu_rounded,
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SearchScreen()),
                      ),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 10),
                            Text('Search any place on Earth…', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Map style switcher
          Positioned(
            right: 16,
            bottom: 32,
            child: Column(
              children: [
                _circleButton(
                  icon: Icons.layers_rounded,
                  onTap: () => _showLayerPicker(context),
                ),
                const SizedBox(height: 10),
                _circleButton(
                  icon: Icons.my_location_rounded,
                  onTap: _goToMyLocation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Theme.of(context).cardColor.withOpacity(0.9),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }

  void _showLayerPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: MapLayerStyle.values.map((style) {
            return ListTile(
              leading: const Icon(Icons.map_rounded),
              title: Text(_labelFor(style)),
              onTap: () {
                ref.read(mapStyleProvider.notifier).state = style;
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  String _labelFor(MapLayerStyle style) {
    switch (style) {
      case MapLayerStyle.streets:
        return 'Streets';
      case MapLayerStyle.dark:
        return 'Dark Mode';
      case MapLayerStyle.light:
        return 'Light Mode';
      case MapLayerStyle.terrain:
        return 'Terrain';
    }
  }

  String _tileUrlFor(MapLayerStyle style, bool isDark) {
    switch (style) {
      case MapLayerStyle.dark:
        return ApiConstants.osmDarkTileUrl;
      case MapLayerStyle.light:
        return ApiConstants.osmLightTileUrl;
      case MapLayerStyle.terrain:
        return ApiConstants.osmTerrainTileUrl;
      case MapLayerStyle.streets:
        return ApiConstants.osmTileUrl;
    }
  }

  void _openPlaceSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PlaceBottomSheet(),
    );
  }

  /// Requests device location permission (if needed) and centers the map
  /// on the user's real GPS position. Falls back to a friendly message
  /// if location services are disabled or permission is denied — never
  /// fails silently.
  Future<void> _goToMyLocation() async {
    final messenger = ScaffoldMessenger.of(context);

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Location services are turned off on this device.')),
      );
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Location permission was denied.')),
        );
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Location permission is permanently denied. Enable it in system settings.')),
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final point = LatLng(position.latitude, position.longitude);
      _mapController.move(point, 14);
      ref.read(selectedPointProvider.notifier).state = point;
      _openPlaceSheet();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not get your location: $e')));
    }
  }
}
