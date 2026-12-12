import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/album_artwork.dart';
import 'itunes_album.dart';

class ItunesAlbumCard extends StatelessWidget {
  const ItunesAlbumCard({super.key, required this.album});

  final ItunesAlbum album;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            AlbumArtwork(coverUrl: album.artworkUrl, size: 180),

            const SizedBox(height: 16),

            Text(
              album.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),

            const SizedBox(height: 6),

            Text(
              album.artist,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 16),

            InkWell(
              onTap: () => _openItunes(context),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: SvgPicture.asset(
                  'assets/branding/itunes_badge.svg',
                  height: 42,
                  semanticsLabel: 'Get it on iTunes Store',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openItunes(BuildContext context) async {
    final uri = Uri.tryParse(album.storeUrl);

    var opened = false;

    if (uri != null &&
        uri.scheme == 'https' &&
        (uri.host == 'music.apple.com' || uri.host == 'itunes.apple.com')) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } on Exception {
        opened = false;
      }
    }

    if (!context.mounted) return;

    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open iTunes Store.')),
      );
    }
  }
}
