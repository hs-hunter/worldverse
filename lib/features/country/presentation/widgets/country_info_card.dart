import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/glass_card.dart';
import '../../data/models/country_model.dart';

class CountryInfoCard extends StatelessWidget {
  final CountryModel country;
  const CountryInfoCard({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat.decimalPattern();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: country.flagPng,
                  width: 56,
                  height: 38,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Text(country.flagEmoji, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(country.name, style: Theme.of(context).textTheme.titleLarge),
                    if (country.officialName != country.name)
                      Text(country.officialName, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              if (country.coatOfArmsPng != null)
                CachedNetworkImage(imageUrl: country.coatOfArmsPng!, width: 40, height: 40),
            ],
          ),
          const Divider(height: 28),
          Wrap(
            spacing: 20,
            runSpacing: 12,
            children: [
              if (country.capital != null) _fact(context, 'Capital', country.capital!),
              if (country.population != null)
                _fact(context, 'Population', numberFormat.format(country.population)),
              if (country.areaSqKm != null)
                _fact(context, 'Area', '${numberFormat.format(country.areaSqKm!.round())} km²'),
              if (country.region != null) _fact(context, 'Region', country.region!),
              if (country.subregion != null) _fact(context, 'Subregion', country.subregion!),
              if (country.currencies.isNotEmpty)
                _fact(context, 'Currency', country.currencies.join(', ')),
              if (country.languages.isNotEmpty)
                _fact(context, 'Languages', country.languages.join(', ')),
              if (country.timezones.isNotEmpty)
                _fact(context, 'Time Zones', country.timezones.take(3).join(', ')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fact(BuildContext context, String label, String value) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
