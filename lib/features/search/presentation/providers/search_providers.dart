import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_boxes.dart';
import '../../../map/presentation/providers/map_providers.dart';
import '../../data/datasources/search_service.dart';

final searchServiceProvider = Provider<SearchService>(
  (ref) => SearchService(ref.watch(apiClientProvider)),
);

final searchQueryProvider = StateProvider<String>((ref) => '');

/// Debounces the raw query text by 400ms before hitting the network,
/// so we don't fire a request on every keystroke.
final debouncedQueryProvider = StreamProvider.autoDispose<String>((ref) {
  final controller = StreamController<String>();
  Timer? timer;

  ref.listen<String>(searchQueryProvider, (previous, next) {
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 400), () {
      if (!controller.isClosed) controller.add(next);
    });
  }, fireImmediately: true);

  ref.onDispose(() {
    timer?.cancel();
    controller.close();
  });

  return controller.stream;
});

final searchResultsProvider = FutureProvider.autoDispose<List<SearchResultItem>>((ref) async {
  final debounced = ref.watch(debouncedQueryProvider);
  return debounced.when(
    data: (query) async {
      if (query.trim().isEmpty) return [];
      final service = ref.watch(searchServiceProvider);
      return service.search(query);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Recent search history, persisted locally with Hive so it survives
/// app restarts.
class SearchHistoryNotifier extends StateNotifier<List<String>> {
  SearchHistoryNotifier() : super(_load());

  static Box get _box => Hive.box(HiveBoxes.searchHistory);

  static List<String> _load() {
    final raw = _box.get('recent', defaultValue: <dynamic>[]) as List;
    return raw.map((e) => e.toString()).toList();
  }

  void add(String query) {
    final updated = [query, ...state.where((q) => q != query)];
    state = updated.take(15).toList();
    _box.put('recent', state);
  }

  void clear() {
    state = [];
    _box.put('recent', state);
  }
}

final searchHistoryProvider = StateNotifierProvider<SearchHistoryNotifier, List<String>>(
  (ref) => SearchHistoryNotifier(),
);

/// Static "trending" seed list — popular destinations shown before the
/// user has any search history. Not fetched from the network since
/// there's no free trending-places API; presented transparently as
/// curated picks rather than pretending it's live analytics.
final trendingSearchesProvider = Provider<List<String>>((ref) => const [
      'Paris, France',
      'Tokyo, Japan',
      'New York City',
      'Mount Everest',
      'The Great Barrier Reef',
      'Machu Picchu',
      'Kolkata, India',
      'Dubai, UAE',
      'Santorini, Greece',
      'Cape Town, South Africa',
    ]);
