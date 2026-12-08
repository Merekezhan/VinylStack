import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../collection/collection_notifier.dart';
import '../diary/diary_notifier.dart';
import 'collection_chart.dart';
import 'music_statistics.dart';
import 'stat_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final collection = context.watch<CollectionNotifier>();
    final diary = context.watch<DiaryNotifier>();

    final loading = collection.isLoading || diary.isLoading;

    final error = collection.error ?? diary.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              Future.wait<void>([collection.refresh(), diary.load()]),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'YOUR JOURNEY IN NUMBERS',
                style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 2),
              ),

              const SizedBox(height: 8),

              Text(
                'Music Statistics',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),

              const SizedBox(height: 8),

              const Text('Every record is part of your story.'),

              const SizedBox(height: 24),

              if (loading)
                const Center(child: CircularProgressIndicator())
              else if (error != null) ...[
                Text(error.message, textAlign: TextAlign.center),

                const SizedBox(height: 12),

                FilledButton(
                  onPressed: () async {
                    await collection.retry();
                    await diary.retry();
                  },
                  child: const Text('Retry'),
                ),
              ] else ...[
                _buildOverview(context, collection, diary),

                const SizedBox(height: 24),

                CollectionChart(
                  counts: MusicStatistics.statusCounts(collection.items),
                ),

                const SizedBox(height: 24),

                _buildTopArtists(context, collection),

                const SizedBox(height: 24),

                _buildMoods(context, diary),

                const SizedBox(height: 24),

                _buildMostPlayed(context, diary),

                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverview(
    BuildContext context,
    CollectionNotifier collection,
    DiaryNotifier diary,
  ) {
    final cards = [
      StatCard(
        value: '${collection.totalCount}',
        label: 'Total Records',
        icon: Icons.album_outlined,
      ),
      StatCard(
        value: collection.averageRating.toStringAsFixed(1),
        label: 'Average Rating',
        icon: Icons.star_outline,
      ),
      StatCard(
        value: '${collection.favoriteCount}',
        label: 'Favorite Records',
        icon: Icons.favorite_border,
      ),
      StatCard(
        value: '${diary.totalSessions}',
        label: 'Listening Sessions',
        icon: Icons.headphones,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.4;

        final columns = largeText
            ? 1
            : constraints.maxWidth >= 600
            ? 4
            : 2;

        const spacing = 12.0;

        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(width: width, child: card);
          }).toList(),
        );
      },
    );
  }

  Widget _buildTopArtists(BuildContext context, CollectionNotifier collection) {
    final artists = MusicStatistics.topArtists(collection.items);

    return _buildBars(
      context,
      title: 'Top Artists',
      values: artists,
      emptyMessage: 'No artists in your collection yet.',
    );
  }

  Widget _buildMoods(BuildContext context, DiaryNotifier diary) {
    final moods = MusicStatistics.moodCounts(diary.entries);

    return _buildBars(
      context,
      title: 'Listening Moods',
      values: {
        for (final entry in moods.entries)
          '${entry.key.emoji} ${entry.key.label}': entry.value,
      },
      emptyMessage: 'Log your first listening session.',
    );
  }

  Widget _buildBars(
    BuildContext context, {
    required String title,
    required Map<String, int> values,
    required String emptyMessage,
  }) {
    final theme = Theme.of(context);

    final maxValue = values.values.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),

            const SizedBox(height: 20),

            if (maxValue == 0)
              Text(emptyMessage)
            else
              ...values.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          Text('${entry.value}'),
                        ],
                      ),

                      const SizedBox(height: 8),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: entry.value / maxValue,
                          minHeight: 8,
                          color: theme.colorScheme.secondary,
                          backgroundColor: theme.colorScheme.outline.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildMostPlayed(BuildContext context, DiaryNotifier diary) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.headphones, size: 48, color: theme.colorScheme.primary),

            const SizedBox(height: 12),

            Text(
              'MOST PLAYED RECORD',
              style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 2),
            ),

            const SizedBox(height: 12),

            Text(
              MusicStatistics.mostPlayedAlbum(diary.entries),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}
