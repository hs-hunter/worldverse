import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/storage/hive_boxes.dart';
import 'features/favorites/data/models/favorite_place_model.dart';
import 'app.dart';

/// WorldVerse entry point.
///
/// Initializes local storage (Hive) before the app starts so that
/// favorites/bookmarks and cached settings are available immediately,
/// then boots the app inside a Riverpod [ProviderScope].
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(FavoritePlaceModelAdapter());

  await Hive.openBox<FavoritePlaceModel>(HiveBoxes.favorites);
  await Hive.openBox(HiveBoxes.settings);
  await Hive.openBox(HiveBoxes.searchHistory);

  runApp(const ProviderScope(child: WorldVerseApp()));
}
