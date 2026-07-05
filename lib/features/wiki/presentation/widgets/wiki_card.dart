import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/glass_card.dart';
import '../providers/wiki_providers.dart';

class WikiCard extends ConsumerWidget {
  const WikiCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(placeSummaryProvider);

    return summaryAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (summary) {
        if (summary == null || summary.extract.isEmpty) return const SizedBox.shrink();
        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.menu_book_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text('About', style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
              const SizedBox(height: 10),
              Text(summary.extract, style: Theme.of(context).textTheme.bodyLarge),
              if (summary.pageUrl != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => launchUrl(Uri.parse(summary.pageUrl!), mode: LaunchMode.externalApplication),
                  child: const Text('Read more on Wikipedia'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
