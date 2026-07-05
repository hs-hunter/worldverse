/// Central registry of Hive box names so every feature references
/// the same string constants instead of duplicating magic strings.
class HiveBoxes {
  HiveBoxes._();

  static const String favorites = 'favorites_box';
  static const String settings = 'settings_box';
  static const String searchHistory = 'search_history_box';
}
