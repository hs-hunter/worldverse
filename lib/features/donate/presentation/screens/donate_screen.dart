import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/glass_card.dart';

/// Donation destinations. Replace these placeholder handles/URLs with
/// your real payment identifiers before publishing — they're left as
/// clearly-marked placeholders (not fake working links) since only you
/// can provide your actual UPI ID, PayPal.me link, etc.
class _DonateOption {
  final String label;
  final IconData icon;
  final String url;
  const _DonateOption(this.label, this.icon, this.url);
}

class DonateScreen extends StatelessWidget {
  const DonateScreen({super.key});

  static const _options = [
    _DonateOption('PayPal', Icons.payment_rounded, 'https://paypal.me/YOUR_PAYPAL_HANDLE'),
    _DonateOption('Buy Me a Coffee', Icons.coffee_rounded, 'https://www.buymeacoffee.com/YOUR_HANDLE'),
    _DonateOption('GitHub Sponsors', Icons.favorite_rounded, 'https://github.com/sponsors/YOUR_GITHUB'),
    _DonateOption('Patreon', Icons.star_rounded, 'https://www.patreon.com/YOUR_HANDLE'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Support WorldVerse')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.favorite_rounded, size: 56, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            'WorldVerse is built and maintained independently. If it helps you explore the '
            'world, consider supporting its development — every contribution goes directly '
            'toward new features, better data coverage, and server costs.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          ..._options.map(
            (o) => GlassCard(
              margin: const EdgeInsets.only(bottom: 12),
              onTap: () => launchUrl(Uri.parse(o.url), mode: LaunchMode.externalApplication),
              child: Row(
                children: [
                  Icon(o.icon),
                  const SizedBox(width: 14),
                  Expanded(child: Text(o.label, style: Theme.of(context).textTheme.titleLarge)),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Note: the links above use placeholder handles. Update them in '
            'lib/features/donate/presentation/screens/donate_screen.dart with your real '
            'PayPal.me, Buy Me a Coffee, GitHub Sponsors, and Patreon links before publishing.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
