import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import '../../../map/presentation/providers/map_providers.dart';
import '../../../map/presentation/screens/map_screen.dart';
import '../../../search/presentation/providers/search_providers.dart';
import '../../../search/presentation/screens/search_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _globeController;

  @override
  void initState() {
    super.initState();
    _globeController = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
  }

  @override
  void dispose() {
    _globeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trending = ref.watch(trendingSearchesProvider);
    final favoritesAsync = ref.watch(favoritesListProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark ? AppColors.darkBgGradient : AppColors.lightBgGradient,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  const Spacer(),
                  Text('WorldVerse', style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 12),

              // Animated globe hero
              SizedBox(
                height: 220,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _globeController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _globeController.value * 6.28318,
                        child: child,
                      );
                    },
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const SweepGradient(colors: [...AppColors.globeGradient, AppColors.primary]),
                        boxShadow: [
                          BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 60, spreadRadius: 10),
                        ],
                      ),
                      child: const Icon(Icons.public_rounded, size: 90, color: Colors.white),
                    ),
                  ),
                ),
              ),

              Text(
                'The Entire World In Your Hands',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Tap anywhere on the map or search for any place on Earth.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),

              // Search bar
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                child: GlassCard(
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      Text('Search any place on Earth…', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () {
                  ref.read(selectedPointProvider.notifier).state = null;
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen()));
                },
                icon: const Icon(Icons.explore_rounded),
                label: const Text('Explore the World Map'),
              ),
              const SizedBox(height: 24),

              Text('Trending Destinations', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: trending.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) => ActionChip(
                    avatar: const Icon(Icons.trending_up_rounded, size: 16),
                    label: Text(trending[index]),
                    onPressed: () {
                      ref.read(searchQueryProvider.notifier).state = trending[index];
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              favoritesAsync.when(
                data: (favorites) {
                  if (favorites.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your Favorites', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      ...favorites.take(3).map(
                            (fav) => GlassCard(
                              margin: const EdgeInsets.only(bottom: 10),
                              onTap: () {
                                ref.read(selectedPointProvider.notifier).state =
                                    LatLng(fav.latitude, fav.longitude);
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen()));
                              },
                              child: Row(
                                children: [
                                  const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(fav.name)),
                                ],
                              ),
                            ),
                          ),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
