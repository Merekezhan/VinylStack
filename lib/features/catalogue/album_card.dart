import 'package:flutter/material.dart';

import '../artwork/itunes_artwork.dart';
import 'album.dart';

class AlbumCard extends StatelessWidget {
  const AlbumCard({super.key, required this.album, this.onTap});

  final Album album;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  return ItunesArtwork(
                    title: album.title,
                    artist: album.artistName,
                    size: constraints.maxWidth,
                    isFake: album.id.startsWith('fake-'),
                  );
                },
              ),
              const SizedBox(height: 12),
              Text(album.title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                album.artistName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                album.releaseYear,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
