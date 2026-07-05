import 'package:hive/hive.dart';

/// A place the user has saved. Hand-written [TypeAdapter] below — this
/// avoids requiring `build_runner` codegen to be run before the app
/// compiles for the first time, keeping the "just works" promise.
class FavoritePlaceModel {
  final String id; // "lat,lng" — stable + unique per coordinate
  final String name;
  final double latitude;
  final double longitude;
  final String? countryCode;
  final DateTime savedAt;

  FavoritePlaceModel({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.countryCode,
    required this.savedAt,
  });
}

class FavoritePlaceModelAdapter extends TypeAdapter<FavoritePlaceModel> {
  @override
  final int typeId = 1;

  @override
  FavoritePlaceModel read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return FavoritePlaceModel(
      id: fields[0] as String,
      name: fields[1] as String,
      latitude: fields[2] as double,
      longitude: fields[3] as double,
      countryCode: fields[4] as String?,
      savedAt: DateTime.fromMillisecondsSinceEpoch(fields[5] as int),
    );
  }

  @override
  void write(BinaryWriter writer, FavoritePlaceModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.latitude)
      ..writeByte(3)
      ..write(obj.longitude)
      ..writeByte(4)
      ..write(obj.countryCode)
      ..writeByte(5)
      ..write(obj.savedAt.millisecondsSinceEpoch);
  }
}
