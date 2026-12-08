import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/album_artwork.dart';
import '../collection/collection_form_screen.dart';
import '../collection/collection_item.dart';
import '../collection/collection_notifier.dart';
import 'roulette_notifier.dart';
import 'vinyl_disc.dart';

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

              const SizedBox(height: 32),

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

            AlbumArtwork(coverUrl: item.coverUrl, size: 120),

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

  Future<void> _spin() async {
    final roulette = context.read<RouletteNotifier>();

    final items = context.read<CollectionNotifier>().items;

    if (!roulette.startSpin(items)) {
      return;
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
