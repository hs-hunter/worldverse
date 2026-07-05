import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../map/presentation/providers/map_providers.dart';
import '../../../map/presentation/screens/map_screen.dart';
import '../../data/repositories/favorites_repository.dart';
import '../providers/favorites_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favoritesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => Center(child: Text('$e')),
        data: (favorites) {
          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No favorites yet. Tap the heart icon on any place to save it here.',
                    textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final fav = favorites[index];
              return GlassCard(
                onTap: () {
                  ref.read(selectedPointProvider.notifier).state = LatLng(fav.latitude, fav.longitude);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen()));
                },
                child: Row(
                  children: [
                    const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(fav.name, style: Theme.of(context).textTheme.titleLarge),
                          Text('${fav.latitude.toStringAsFixed(4)}, ${fav.longitude.toStringAsFixed(4)}',
                              style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => ref
                          .read(favoritesRepositoryProvider)
                          .remove(fav.latitude, fav.longitude),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
