import '../../../../core/network/network_exceptions.dart';
import '../../../../core/utils/result.dart';
import '../datasources/geocoding_service.dart';
import '../models/place_model.dart';

class LocationRepository {
  final GeocodingService _geocodingService;
  LocationRepository(this._geocodingService);

  Future<Result<PlaceModel>> resolvePlace(double lat, double lng) async {
    try {
      final place = await _geocodingService.reverseGeocode(lat, lng);
      return Result.success(place);
    } on ApiException catch (e) {
      return Result.failure(e.message, cause: e);
    } catch (e) {
      return Result.failure('Could not identify this location. Please try again.', cause: e);
    }
  }

  Future<double?> getElevation(double lat, double lng) {
    return _geocodingService.getElevation(lat, lng);
  }
}
