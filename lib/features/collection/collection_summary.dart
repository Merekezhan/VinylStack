import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'collection_notifier.dart';

class CollectionSummary extends StatelessWidget {
  const CollectionSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final total = context.select<CollectionNotifier, int>(
      (notifier) => notifier.totalCount,
    );

    final owned = context.select<CollectionNotifier, int>(
      (notifier) => notifier.ownedCount,
    );

    final wishlist = context.select<CollectionNotifier, int>(
      (notifier) => notifier.wishlistCount,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _statCard(
            context,
            value: total,
            label: 'Records',
            icon: Icons.album_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _statCard(
            context,
            value: owned,
            label: 'Owned',
            icon: Icons.library_music_outlined,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _statCard(
            context,
            value: wishlist,
            label: 'Wishlist',
            icon: Icons.favorite_border,
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context, {
    required int value,
    required String label,
    required IconData icon,
  }) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 22),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
