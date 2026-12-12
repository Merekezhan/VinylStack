import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/album_artwork.dart';
import 'itunes_album.dart';
import 'itunes_repository.dart';

class ItunesArtwork extends StatefulWidget {
  const ItunesArtwork({
    super.key,
    required this.title,
    required this.artist,
    required this.size,
    this.isFake = false,
  });

  final String title;
  final String artist;
  final double size;
  final bool isFake;

  @override
  State<ItunesArtwork> createState() => _ItunesArtworkState();
}

class _ItunesArtworkState extends State<ItunesArtwork> {
  late Future<ItunesAlbum?> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadArtwork();
  }

  @override
  void didUpdateWidget(covariant ItunesArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.title != widget.title ||
        oldWidget.artist != widget.artist ||
        oldWidget.isFake != widget.isFake) {
      _future = _loadArtwork();
    }
  }

  Future<ItunesAlbum?> _loadArtwork() async {
    if (widget.isFake ||
        widget.title.trim().isEmpty ||
        widget.artist.trim().isEmpty) {
      return null;
    }

    final repository = context.read<ItunesRepository>();

    try {
      final results = await repository.search(
        title: widget.title,
        artist: widget.artist,
      );

      for (final album in results) {
        if (_normalize(album.title) == _normalize(widget.title) &&
            _normalize(album.artist) == _normalize(widget.artist)) {
          return album;
        }
      }

      return null;
    } on ApiException {
      return null;
    }
  }

  String _normalize(String value) {
    return value.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ItunesAlbum?>(
      future: _future,
      builder: (context, snapshot) {
        final album = snapshot.data;

        return Column(
          children: [
            AlbumArtwork(coverUrl: album?.artworkUrl, size: widget.size),
            if (album != null) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: () => _openItunes(album.storeUrl),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: SvgPicture.asset(
                    'assets/branding/itunes_badge.svg',
                    height: 30,
                    width: 105,
                    fit: BoxFit.contain,
                    semanticsLabel: 'Get it on iTunes Store',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _openItunes(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.scheme != 'https' ||
        (uri.host != 'music.apple.com' && uri.host != 'itunes.apple.com')) {
      return;
    }

    var opened = false;

    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }

    if (!mounted) return;

    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open iTunes Store.')),
      );
    }
  }
}
