import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../collection/collection_form_screen.dart';
import '../artwork/itunes_artwork.dart';
import '../collection/collection_item.dart';
import '../collection/collection_notifier.dart';
import '../collection/collection_status.dart';
import 'album.dart';
import 'album_collection_info.dart';
import '../artwork/itunes_section.dart';

class AlbumDetailsScreen extends StatelessWidget {
  const AlbumDetailsScreen({super.key, required this.album});

  final Album album;

  bool get _isFake => album.id.startsWith('fake-');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final collection = context.watch<CollectionNotifier>();

    final collectionInfo = AlbumCollectionInfo.join(album, collection.items);

    final alreadyAdded = collectionInfo.isInCollection;

    final isBusy = collection.isLoading || collection.isSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Album Details'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ItunesArtwork(
                      title: album.title,
                      artist: album.artistName,
                      size: 260,
                      isFake: _isFake,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    album.title,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    album.artistName,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${album.releaseYear} · '
                    '${album.releaseGroup?.primaryType ?? "Release"}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 28),

                  _buildInformation(context),
                  if (!_isFake) ...[
                    const SizedBox(height: 24),

                    ItunesSection(title: album.title, artist: album.artistName),
                  ],

                  if (collectionInfo.isInCollection) ...[
                    const SizedBox(height: 16),
                    _buildCollectionInformation(context, collectionInfo),
                  ],

                  const SizedBox(height: 24),

                  if (isBusy)
                    const Center(child: CircularProgressIndicator())
                  else if (collection.isOffline)
                    const FilledButton(
                      onPressed: null,
                      child: Text('Collection unavailable offline'),
                    )
                  else if (alreadyAdded)
                    const FilledButton(
                      onPressed: null,
                      child: Text('Already in Collection'),
                    )
                  else ...[
                    FilledButton.icon(
                      onPressed: () => _addToCollection(
                        context,
                        CollectionStatus.inRotation,
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Add to Collection'),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () =>
                          _addToCollection(context, CollectionStatus.wishlist),
                      icon: const Icon(Icons.favorite_border),
                      label: const Text('Add to Wishlist'),
                    ),
                  ],

                  if (collection.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      collection.error?.message ?? '',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    TextButton(
                      onPressed: collection.retry,
                      child: const Text('Retry loading collection'),
                    ),
                  ],

                  const SizedBox(height: 16),

                  if (!_isFake)
                    TextButton.icon(
                      onPressed: () => _openMusicBrainz(context),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('View on MusicBrainz'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionInformation(
    BuildContext context,
    AlbumCollectionInfo info,
  ) {
    final theme = Theme.of(context);
    final item = info.collectionItem;

    if (item == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  info.isWishlist ? Icons.favorite : Icons.check_circle,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    info.isWishlist ? 'In your wishlist' : 'In your collection',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _infoRow(context, 'Status', item.status.label),
            _infoRow(
              context,
              'Your rating',
              info.rating == null ? 'Not rated' : '${info.rating}/5',
            ),
            _infoRow(context, 'Pressing', info.pressing),
            if (info.review?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Text('Personal review', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Text(info.review ?? ''),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: !context.watch<CollectionNotifier>().canModify
                    ? null
                    : () async {
                        await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => CollectionFormScreen(item: item),
                          ),
                        );
                      },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Collection Record'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformation(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Release Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 16),

            _infoRow(context, 'Release date', album.releaseDate),

            _infoRow(context, 'Country', album.country),

            _infoRow(context, 'Packaging', album.packaging),

            _infoRow(context, 'Status', album.status),

            _infoRow(context, 'Release type', album.releaseGroup?.primaryType),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String? value) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value == null || value.isEmpty ? 'Unknown' : value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToCollection(
    BuildContext context,
    CollectionStatus status,
  ) async {
    final draft = CollectionItem(
      id: '',
      releaseId: album.id,
      releaseGroupId: album.releaseGroup?.id ?? '',
      albumTitle: album.title,
      artist: album.artistName,
      releaseYear: album.releaseYear,
      pressing: 'Unknown Edition',
      status: status,
      coverUrl: _isFake ? null : album.coverUrl,
    );

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CollectionFormScreen(item: draft)),
    );

    if (!context.mounted || saved != true) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == CollectionStatus.wishlist
              ? 'Record saved!'
              : 'Added to your collection!',
        ),
      ),
    );
  }

  Future<void> _openMusicBrainz(BuildContext context) async {
    final uri = Uri.https('musicbrainz.org', '/release/${album.id}');

    var opened = false;

    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }

    if (!context.mounted) {
      return;
    }

    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open MusicBrainz.')),
      );
    }
  }
}
