import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../artwork/itunes_artwork.dart';
import '../collection/collection_notifier.dart';
import 'diary_entry.dart';
import 'diary_form_screen.dart';
import 'diary_notifier.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<DiaryNotifier>();
    final collection = context.watch<CollectionNotifier>();

    final canAdd =
        collection.ownedCount > 0 &&
        !collection.isLoading &&
        collection.error == null &&
        !notifier.isLoading &&
        !notifier.isSaving &&
        notifier.error == null;

    return RefreshIndicator(
      onRefresh: notifier.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeader(context, canAdd),

          const SizedBox(height: 24),

          if (notifier.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (notifier.error != null) ...[
            Text(notifier.error?.message ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: notifier.retry,
              child: const Text('Retry'),
            ),
          ] else ...[
            _buildSummary(context, notifier),

            const SizedBox(height: 24),

            if (notifier.entries.isEmpty)
              _buildEmpty(context, canAdd)
            else ...[
              Text(
                'Recent memories',
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 16),

              ...notifier.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildEntry(context, entry),
                ),
              ),
            ],
          ],

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: canAdd ? () => _openForm(context) : null,
            icon: const Icon(Icons.add),
            label: const Text('Log a Listening Session'),
          ),

          if (collection.ownedCount == 0)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Add an owned record to your collection first.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool canAdd) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MEMORIES IN MUSIC',
                style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Text(
                'Listening Diary',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Remember every listening moment.'),
            ],
          ),
        ),
        IconButton.filled(
          onPressed: canAdd ? () => _openForm(context) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context, DiaryNotifier notifier) {
    return Row(
      children: [
        Expanded(
          child: _stat(context, notifier.totalSessions, 'Listening sessions'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _stat(context, notifier.uniqueRecords, 'Unique records'),
        ),
      ],
    );
  }

  Widget _stat(BuildContext context, int value, String label) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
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

  Widget _buildEmpty(BuildContext context, bool canAdd) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 72,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(height: 16),
          Text(
            'Your story starts here',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            canAdd
                ? 'Log your first listening session.'
                : 'Add a record to begin your musical diary.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEntry(BuildContext context, DiaryEntry entry) {
    final theme = Theme.of(context);
    final busy = context.watch<DiaryNotifier>().isSaving;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(entry.listenedAt),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                PopupMenuButton<String>(
                  enabled: !busy,
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openForm(context, entry: entry);
                    } else {
                      _delete(context, entry);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),

            Row(
              children: [
                ItunesArtwork(
                  title: entry.albumTitle,
                  artist: entry.artist,
                  size: 110,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.albumTitle, style: theme.textTheme.titleLarge),
                      Text(entry.artist),
                      const SizedBox(height: 8),
                      Text(entry.moodLabel),
                    ],
                  ),
                ),
              ],
            ),

            if (entry.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              Text(
                entry.notes,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {DiaryEntry? entry}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => DiaryFormScreen(entry: entry)),
    );
  }

  Future<void> _delete(BuildContext context, DiaryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Memory?'),
        content: const Text('This listening session will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;

    await context.read<DiaryNotifier>().delete(entry.id);
  }
}
