import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'itunes_album_card.dart';
import 'itunes_notifier.dart';
import 'itunes_repository.dart';

class ItunesSection extends StatefulWidget {
  const ItunesSection({super.key, required this.title, required this.artist});

  final String title;
  final String artist;

  @override
  State<ItunesSection> createState() => _ItunesSectionState();
}

class _ItunesSectionState extends State<ItunesSection> {
  bool _requested = false;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ItunesNotifier(context.read<ItunesRepository>()),
      child: Consumer<ItunesNotifier>(
        builder: (context, notifier, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Find on iTunes',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              if (!_requested)
                OutlinedButton.icon(
                  onPressed: () => _search(notifier),
                  icon: const Icon(Icons.music_note),
                  label: const Text('Find Album Artwork'),
                )
              else if (notifier.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (notifier.error != null) ...[
                Text(
                  notifier.error?.message ?? '',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => _search(notifier),
                  child: const Text('Retry'),
                ),
              ] else
                _buildResults(notifier),
            ],
          );
        },
      ),
    );
  }

  Widget _buildResults(ItunesNotifier notifier) {
    final matches = notifier.items.where((album) {
      return _normalize(album.title) == _normalize(widget.title) &&
          _normalize(album.artist) == _normalize(widget.artist);
    }).toList();

    if (matches.isEmpty) {
      return const Text(
        'No matching album found on iTunes.',
        textAlign: TextAlign.center,
      );
    }

    return ItunesAlbumCard(album: matches.first);
  }

  String _normalize(String value) {
    return value.trim().toLowerCase();
  }

  Future<void> _search(ItunesNotifier notifier) async {
    setState(() {
      _requested = true;
    });

    await notifier.search(title: widget.title, artist: widget.artist);
  }
}
