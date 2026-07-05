import 'package:hive/hive.dart';

import '../../../../core/storage/hive_boxes.dart';
import '../models/favorite_place_model.dart';

class FavoritesRepository {
  Box<FavoritePlaceModel> get _box => Hive.box<FavoritePlaceModel>(HiveBoxes.favorites);

  List<FavoritePlaceModel> getAll() {
    final list = _box.values.toList();
    list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return list;
  }

  bool isFavorite(double lat, double lng) => _box.containsKey(_keyFor(lat, lng));

  Future<void> add(FavoritePlaceModel place) => _box.put(place.id, place);

  Future<void> remove(double lat, double lng) => _box.delete(_keyFor(lat, lng));

  Future<void> toggle(FavoritePlaceModel place) async {
    if (isFavorite(place.latitude, place.longitude)) {
      await remove(place.latitude, place.longitude);
    } else {
      await add(place);
    }
  }

  String _keyFor(double lat, double lng) =>
      '${lat.toStringAsFixed(5)},${lng.toStringAsFixed(5)}';
}
