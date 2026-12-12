import 'package:flutter/material.dart';

import '../artwork/itunes_artwork.dart';
import 'collection_item.dart';

class CollectionCard extends StatelessWidget {
  const CollectionCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    this.isBusy = false,
  });

  final CollectionItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ItunesArtwork(
              title: item.albumTitle,
              artist: item.artist,
              size: 110,
              isFake: item.releaseId.startsWith('fake-'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.albumTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${item.artist} · ${item.releaseYear}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildRating(context),
                  const SizedBox(height: 8),
                  _buildStatus(context),
                  if (item.review?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.review ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              enabled: !isBusy,
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    onEdit();
                  case 'delete':
                    onDelete();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Delete'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    final rating = item.rating;

    if (rating == null) {
      return Text('Not rated', style: Theme.of(context).textTheme.bodySmall);
    }

    return Wrap(
      children: List.generate(5, (index) {
        return Icon(
          index + 1 <= rating ? Icons.star : Icons.star_border,
          size: 17,
          color: Theme.of(context).colorScheme.secondary,
        );
      }),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        item.status.label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
