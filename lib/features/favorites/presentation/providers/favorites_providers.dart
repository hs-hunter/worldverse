import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_boxes.dart';
import '../../data/models/favorite_place_model.dart';
import '../../data/repositories/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) => FavoritesRepository());

/// Rebuilds automatically whenever the Hive favorites box changes,
/// so the UI stays in sync across screens without manual refresh calls.
final favoritesListProvider = StreamProvider.autoDispose<List<FavoritePlaceModel>>((ref) async* {
  final repo = ref.watch(favoritesRepositoryProvider);
  yield repo.getAll();
  final box = Hive.box<FavoritePlaceModel>(HiveBoxes.favorites);
  await for (final _ in box.watch()) {
    yield repo.getAll();
  }
});

final isFavoriteProvider = Provider.family<bool, ({double lat, double lng})>((ref, coords) {
  final repo = ref.watch(favoritesRepositoryProvider);
  // Depend on the stream so this recomputes when favorites change.
  ref.watch(favoritesListProvider);
  return repo.isFavorite(coords.lat, coords.lng);
});
