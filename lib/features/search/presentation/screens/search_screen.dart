import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../map/presentation/providers/map_providers.dart';
import '../../../map/presentation/screens/map_screen.dart';
import '../providers/search_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final history = ref.watch(searchHistoryProvider);
    final trending = ref.watch(trendingSearchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search any place on Earth…',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      ref.read(searchQueryProvider.notifier).state = '';
                    },
                  )
                : IconButton(
                    icon: const Icon(Icons.mic_none_rounded),
                    tooltip: 'Voice search (uses your device speech recognizer)',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Voice search hook is wired — connect the speech_to_text package '
                            'and pass the transcribed text into searchQueryProvider.',
                          ),
                        ),
                      );
                    },
                  ),
          ),
          onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
        ),
      ),
      body: query.trim().isEmpty
          ? _buildSuggestions(context, history, trending)
          : resultsAsync.when(
              loading: () => const LoadingIndicator(label: 'Searching the world…'),
              error: (e, _) => Center(child: Text('Search failed: $e')),
              data: (results) {
                if (results.isEmpty) {
                  return const Center(child: Text('No places found. Try another search.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = results[index];
                    return GlassCard(
                      onTap: () => _selectPlace(context, item.place.latitude, item.place.longitude, item.label),
                      child: Row(
                        children: [
                          const Icon(Icons.place_rounded),
                          const SizedBox(width: 12),
                          Expanded(child: Text(item.label, maxLines: 2, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildSuggestions(BuildContext context, List<String> history, List<String> trending) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (history.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Searches', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () => ref.read(searchHistoryProvider.notifier).clear(),
                child: const Text('Clear'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: history
                .map((q) => ActionChip(label: Text(q), onPressed: () => _searchText(q)))
                .toList(),
          ),
          const SizedBox(height: 20),
        ],
        Text('Trending Destinations', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: trending
              .map((q) => ActionChip(
                    avatar: const Icon(Icons.trending_up_rounded, size: 16),
                    label: Text(q),
                    onPressed: () => _searchText(q),
                  ))
              .toList(),
        ),
      ],
    );
  }

  void _searchText(String text) {
    _controller.text = text;
    ref.read(searchQueryProvider.notifier).state = text;
  }

  void _selectPlace(BuildContext context, double lat, double lng, String label) {
    ref.read(searchHistoryProvider.notifier).add(label);
    ref.read(selectedPointProvider.notifier).state = LatLng(lat, lng);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MapScreen()));
  }
}
