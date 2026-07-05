import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_boxes.dart';

Box get _settingsBox => Hive.box(HiveBoxes.settings);

enum DistanceUnit { metric, imperial }
enum TemperatureUnit { celsius, fahrenheit }

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_load());

  static ThemeMode _load() {
    final saved = _settingsBox.get('theme_mode', defaultValue: 'system') as String;
    return ThemeMode.values.firstWhere((m) => m.name == saved, orElse: () => ThemeMode.system);
  }

  void set(ThemeMode mode) {
    state = mode;
    _settingsBox.put('theme_mode', mode.name);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class DistanceUnitNotifier extends StateNotifier<DistanceUnit> {
  DistanceUnitNotifier() : super(_load());

  static DistanceUnit _load() {
    final saved = _settingsBox.get('distance_unit', defaultValue: 'metric') as String;
    return DistanceUnit.values.firstWhere((u) => u.name == saved, orElse: () => DistanceUnit.metric);
  }

  void set(DistanceUnit unit) {
    state = unit;
    _settingsBox.put('distance_unit', unit.name);
  }
}

final distanceUnitProvider = StateNotifierProvider<DistanceUnitNotifier, DistanceUnit>(
  (ref) => DistanceUnitNotifier(),
);

class TemperatureUnitNotifier extends StateNotifier<TemperatureUnit> {
  TemperatureUnitNotifier() : super(_load());

  static TemperatureUnit _load() {
    final saved = _settingsBox.get('temperature_unit', defaultValue: 'celsius') as String;
    return TemperatureUnit.values.firstWhere((u) => u.name == saved, orElse: () => TemperatureUnit.celsius);
  }

  void set(TemperatureUnit unit) {
    state = unit;
    _settingsBox.put('temperature_unit', unit.name);
  }
}

final temperatureUnitProvider = StateNotifierProvider<TemperatureUnitNotifier, TemperatureUnit>(
  (ref) => TemperatureUnitNotifier(),
);

class BoolSettingNotifier extends StateNotifier<bool> {
  final String key;
  final bool defaultValue;
  BoolSettingNotifier(this.key, this.defaultValue)
      : super(_settingsBox.get(key, defaultValue: defaultValue) as bool);

  void set(bool value) {
    state = value;
    _settingsBox.put(key, value);
  }

  void toggle() => set(!state);
}

final animationsEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>(
  (ref) => BoolSettingNotifier('animations_enabled', true),
);

final reduceMotionProvider = StateNotifierProvider<BoolSettingNotifier, bool>(
  (ref) => BoolSettingNotifier('reduce_motion', false),
);

final autoLocationProvider = StateNotifierProvider<BoolSettingNotifier, bool>(
  (ref) => BoolSettingNotifier('auto_location', true),
);

final searchSuggestionsProvider = StateNotifierProvider<BoolSettingNotifier, bool>(
  (ref) => BoolSettingNotifier('search_suggestions', true),
);

final notificationsEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>(
  (ref) => BoolSettingNotifier('notifications_enabled', true),
);

final analyticsEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>(
  (ref) => BoolSettingNotifier('analytics_enabled', false),
);
