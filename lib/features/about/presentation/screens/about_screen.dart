import 'package:flutter/material.dart';
import '../../../../core/widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About WorldVerse')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.public_rounded, size: 72),
          const SizedBox(height: 12),
          Center(child: Text('WorldVerse', style: Theme.of(context).textTheme.displayMedium)),
          Center(child: Text('Version 1.0.0', style: Theme.of(context).textTheme.bodyMedium)),
          const SizedBox(height: 20),
          GlassCard(
            child: Text(
              'WorldVerse lets you touch or search any location on Earth and instantly see its '
              'administrative hierarchy, live weather, country facts, real photos, and nearby '
              'landmarks — all sourced live from OpenStreetMap, Open-Meteo, REST Countries, and '
              'Wikipedia/Wikimedia Commons.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Data Sources', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const _SourceRow('Map tiles', 'OpenStreetMap / CARTO / OpenTopoMap'),
                const _SourceRow('Geocoding & search', 'Nominatim (OpenStreetMap)'),
                const _SourceRow('Weather & air quality', 'Open-Meteo'),
                const _SourceRow('Elevation', 'Open-Elevation'),
                const _SourceRow('Country facts', 'REST Countries'),
                const _SourceRow('Articles & photos', 'Wikipedia & Wikimedia Commons'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  final String label;
  final String source;
  const _SourceRow(this.label, this.source);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Expanded(flex: 3, child: Text(source, style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
