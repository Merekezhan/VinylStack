import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../artwork/itunes_artwork.dart';
import '../collection/collection_form_screen.dart';
import '../collection/collection_item.dart';
import '../collection/collection_notifier.dart';
import 'roulette_notifier.dart';
import 'vinyl_disc.dart';
import '../../core/env.dart';

import 'dart:async';
import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';

class RouletteScreen extends StatefulWidget {
  const RouletteScreen({super.key});

  @override
  State<RouletteScreen> createState() => _RouletteScreenState();
}

class _RouletteScreenState extends State<RouletteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;

  RouletteNotifier? _notifier;

  AudioPlayer? _audioPlayer;

  bool _musicPlaying = false;
  bool _musicBusy = false;
  bool _musicEnabled = true;
  Future<void>? _audioTask;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _rotation = Tween<double>(
      begin: 0,
      end: 5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _notifier = context.read<RouletteNotifier>();
  }

  @override
  void dispose() {
    unawaited(_disposeAudio());

    _controller.dispose();

    final notifier = _notifier;

    if (notifier != null && notifier.isSpinning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (notifier.isSpinning) {
          notifier.cancelSpin();
        }
      });
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final roulette = context.watch<RouletteNotifier>();
    final collection = context.watch<CollectionNotifier>();

    final available = roulette.availableCount(collection.items);

    final selected = roulette.selected;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),

              Text(
                'LET MUSIC DECIDE',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 2,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Vinyl Roulette',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Not sure what to listen to today?',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              Center(
                child: RotationTransition(
                  turns: _rotation,
                  child: const VinylDisc(),
                ),
              ),

              const SizedBox(height: 24),

              _buildMusicPlayer(context),

              const SizedBox(height: 24),

              if (collection.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (collection.error != null) ...[
                Text(
                  collection.error?.message ?? '',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: collection.retry,
                  child: const Text('Retry'),
                ),
              ] else if (available == 0)
                const Text(
                  'Add records to your collection '
                  'to start spinning.',
                  textAlign: TextAlign.center,
                )
              else if (roulette.isSpinning)
                const Text(
                  'Finding your next record...',
                  textAlign: TextAlign.center,
                )
              else if (selected != null)
                _buildResult(context, selected)
              else
                const Text(
                  'Every spin is a new discovery.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed:
                    roulette.isSpinning ||
                        collection.isLoading ||
                        collection.isSaving ||
                        collection.error != null ||
                        available == 0
                    ? null
                    : _spin,
                icon: const Icon(Icons.shuffle),
                label: Text(
                  roulette.isSpinning
                      ? 'Spinning...'
                      : selected == null
                      ? 'Spin the Record'
                      : 'Spin Again',
                ),
              ),

              const SizedBox(height: 12),

              Text(
                '$available owned records available',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMusicPlayer(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primary,
              child: Icon(
                Icons.music_note_rounded,
                color: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('VINYL RADIO', style: theme.textTheme.labelSmall),
                  const SizedBox(height: 4),
                  Text(
                    Env.rouletteTrackTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    Env.rouletteTrackArtist,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: _musicPlaying ? 'Stop music' : 'Play music',
              onPressed: _musicBusy ? null : _toggleMusic,
              icon: Icon(
                _musicPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, CollectionItem item) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "TODAY'S PICK",
              style: theme.textTheme.labelMedium?.copyWith(
                letterSpacing: 2,
                color: theme.colorScheme.primary,
              ),
            ),

            const SizedBox(height: 16),

            ItunesArtwork(
              title: item.albumTitle,
              artist: item.artist,
              size: 180,
              isFake: item.releaseId.startsWith('fake-'),
            ),

            const SizedBox(height: 16),

            Text(
              item.albumTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),

            const SizedBox(height: 6),

            Text(item.artist),

            Text(item.releaseYear, style: theme.textTheme.bodySmall),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => CollectionFormScreen(item: item),
                  ),
                );
              },
              icon: const Icon(Icons.library_music),
              label: const Text('View Record'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setMusic(bool play) async {
    if (_musicBusy || !mounted) return;

    setState(() {
      _musicBusy = true;
    });

    final task = _changePlayback(play);
    _audioTask = task;

    try {
      await task;
    } finally {
      if (mounted) {
        setState(() {
          _musicBusy = false;
        });
      }
    }
  }

  Future<void> _changePlayback(bool play) async {
    try {
      if (play) {
        final player = _audioPlayer ??= AudioPlayer();

        await player.setReleaseMode(ReleaseMode.loop);

        if (!mounted) return;

        await player.play(AssetSource(Env.rouletteTrack), volume: 0.5);
      } else {
        await _audioPlayer?.stop();
      }

      if (mounted) {
        setState(() {
          _musicPlaying = play;
        });
      }
    } on Exception {
      log('Roulette audio playback failed.', name: 'roulette');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Music is currently unavailable.')),
        );
      }
    }
  }

  Future<void> _disposeAudio() async {
    try {
      await _audioTask;
      await _audioPlayer?.dispose();
    } on Exception {
      log('Could not dispose audio player.', name: 'roulette');
    }
  }

  Future<void> _toggleMusic() async {
    setState(() {
      _musicEnabled = !_musicPlaying;
    });

    await _setMusic(_musicEnabled);
  }

  Future<void> _spin() async {
    final roulette = context.read<RouletteNotifier>();
    final items = context.read<CollectionNotifier>().items;

    if (!roulette.startSpin(items)) {
      return;
    }

    if (_musicEnabled && !_musicPlaying) {
      unawaited(_setMusic(true));
    }

    try {
      await _controller.forward(from: 0).orCancel;

      if (!mounted) return;

      roulette.finishSpin();
    } on TickerCanceled {
      return;
    }
  }
}
