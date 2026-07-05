import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_boxes.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final distanceUnit = ref.watch(distanceUnitProvider);
    final temperatureUnit = ref.watch(temperatureUnitProvider);
    final animations = ref.watch(animationsEnabledProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);
    final autoLocation = ref.watch(autoLocationProvider);
    final suggestions = ref.watch(searchSuggestionsProvider);
    final notifications = ref.watch(notificationsEnabledProvider);
    final analytics = ref.watch(analyticsEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle(context, 'Appearance'),
          _segmented<ThemeMode>(
            context: context,
            label: 'Theme',
            value: themeMode,
            options: const {
              ThemeMode.system: 'System',
              ThemeMode.light: 'Light',
              ThemeMode.dark: 'Dark',
            },
            onChanged: (m) => ref.read(themeModeProvider.notifier).set(m),
          ),
          SwitchListTile(
            title: const Text('Animations'),
            subtitle: const Text('Enable page transitions and micro-interactions'),
            value: animations,
            onChanged: (v) => ref.read(animationsEnabledProvider.notifier).set(v),
          ),
          SwitchListTile(
            title: const Text('Reduce Motion'),
            subtitle: const Text('Minimize movement for accessibility'),
            value: reduceMotion,
            onChanged: (v) => ref.read(reduceMotionProvider.notifier).set(v),
          ),
          const Divider(height: 32),
          _sectionTitle(context, 'Units'),
          _segmented<DistanceUnit>(
            context: context,
            label: 'Distance',
            value: distanceUnit,
            options: const {DistanceUnit.metric: 'Metric (km)', DistanceUnit.imperial: 'Imperial (mi)'},
            onChanged: (u) => ref.read(distanceUnitProvider.notifier).set(u),
          ),
          _segmented<TemperatureUnit>(
            context: context,
            label: 'Temperature',
            value: temperatureUnit,
            options: const {TemperatureUnit.celsius: '°C', TemperatureUnit.fahrenheit: '°F'},
            onChanged: (u) => ref.read(temperatureUnitProvider.notifier).set(u),
          ),
          const Divider(height: 32),
          _sectionTitle(context, 'Location & Search'),
          SwitchListTile(
            title: const Text('Auto-detect Location'),
            subtitle: const Text('Use GPS to center the map on your location at launch'),
            value: autoLocation,
            onChanged: (v) => ref.read(autoLocationProvider.notifier).set(v),
          ),
          SwitchListTile(
            title: const Text('Search Suggestions'),
            subtitle: const Text('Show recent and trending searches'),
            value: suggestions,
            onChanged: (v) => ref.read(searchSuggestionsProvider.notifier).set(v),
          ),
          const Divider(height: 32),
          _sectionTitle(context, 'Notifications & Privacy'),
          SwitchListTile(
            title: const Text('Notifications'),
            value: notifications,
            onChanged: (v) => ref.read(notificationsEnabledProvider.notifier).set(v),
          ),
          SwitchListTile(
            title: const Text('Anonymous Analytics'),
            subtitle: const Text('Help improve WorldVerse by sharing anonymous usage data'),
            value: analytics,
            onChanged: (v) => ref.read(analyticsEnabledProvider.notifier).set(v),
          ),
          const Divider(height: 32),
          _sectionTitle(context, 'Storage'),
          ListTile(
            title: const Text('Clear Image Cache'),
            subtitle: const Text('Frees space used by cached photos and map tiles'),
            trailing: const Icon(Icons.cleaning_services_rounded),
            onTap: () async {
              await DefaultCacheManager().emptyCache();
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Image cache cleared')));
              }
            },
          ),
          ListTile(
            title: const Text('Reset All Settings'),
            trailing: const Icon(Icons.restore_rounded),
            onTap: () async {
              await Hive.box(HiveBoxes.settings).clear();
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Settings reset — restart the app to apply')));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      );

  Widget _segmented<T>({
    required BuildContext context,
    required String label,
    required T value,
    required Map<T, String> options,
    required ValueChanged<T> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          SegmentedButton<T>(
            segments: options.entries
                .map((e) => ButtonSegment(value: e.key, label: Text(e.value)))
                .toList(),
            selected: {value},
            onSelectionChanged: (set) => onChanged(set.first),
          ),
        ],
      ),
    );
  }
}
