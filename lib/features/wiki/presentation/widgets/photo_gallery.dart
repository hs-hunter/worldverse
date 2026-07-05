import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../providers/wiki_providers.dart';

class PhotoGallery extends ConsumerWidget {
  const PhotoGallery({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photosAsync = ref.watch(placePhotosProvider);

    return photosAsync.when(
      loading: () => SizedBox(
        height: 160,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, __) => Shimmer.fromColors(
            baseColor: Colors.grey.shade800,
            highlightColor: Colors.grey.shade600,
            child: Container(
              width: 220,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: Colors.grey),
            ),
          ),
        ),
      ),
      error: (e, _) => const SizedBox.shrink(),
      data: (photos) {
        if (photos.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: photos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final url = photos[index];
              return GestureDetector(
                onTap: () => _openFullScreen(context, photos, index),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    width: 220,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(width: 220, color: Colors.grey.shade800),
                    errorWidget: (_, __, ___) => Container(
                      width: 220,
                      color: Colors.grey.shade800,
                      child: const Icon(Icons.broken_image_rounded, color: Colors.white54),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openFullScreen(BuildContext context, List<String> photos, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenGallery(photos: photos, initialIndex: initialIndex),
      ),
    );
  }
}

class _FullScreenGallery extends StatelessWidget {
  final List<String> photos;
  final int initialIndex;
  const _FullScreenGallery({required this.photos, required this.initialIndex});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: photos.length,
        itemBuilder: (context, index) => InteractiveViewer(
          child: Center(
            child: CachedNetworkImage(imageUrl: photos[index], fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
