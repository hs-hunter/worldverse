import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../map/presentation/providers/map_providers.dart';
import '../../data/datasources/country_service.dart';
import '../../data/models/country_model.dart';

final countryServiceProvider = Provider<CountryService>(
  (ref) => CountryService(ref.watch(apiClientProvider)),
);

/// Fetches country-level facts once the tapped/searched place has been
/// reverse-geocoded and its ISO country code is known.
final currentCountryProvider = FutureProvider.autoDispose<CountryModel?>((ref) async {
  final placeResult = await ref.watch(resolvedPlaceProvider.future);
  final code = placeResult?.when(success: (p) => p.countryCode, failure: (_) => null);
  if (code == null) return null;
  final service = ref.watch(countryServiceProvider);
  return service.getCountryByCode(code);
});
