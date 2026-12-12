import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import 'album_card.dart';
import 'catalogue_notifier.dart';
import 'album_details_screen.dart';
import '../../core/api/api_error_presenter.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(child: _buildHeader(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: TextField(
                onChanged: context.read<CatalogueNotifier>().setQuery,
                decoration: const InputDecoration(
                  hintText: 'Search albums, artists...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(child: _buildBanner(context)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Explore Records',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          if (notifier.isStale)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              sliver: SliverToBoxAdapter(child: _buildOfflineBanner(context)),
            ),
          if (notifier.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (notifier.error != null && notifier.items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildError(context),
            )
          else if (notifier.items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No records found.'),
                ),
              ),
            )
          else ...[
            _buildAlbums(context, notifier),
            SliverToBoxAdapter(child: _buildFooter(context, notifier)),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'YOUR MUSIC JOURNEY',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Discover',
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        const Text('Find your next favorite record.'),
      ],
    );
  }

  Widget _buildBanner(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.burgundy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VINYLSTACK',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.gold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Music worth keeping.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: AppColors.ivory,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Every record tells a story.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.cream,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.album, size: 76, color: AppColors.gold),
        ],
      ),
    );
  }

  Widget _buildAlbums(BuildContext context, CatalogueNotifier notifier) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;

          final textScale = MediaQuery.textScalerOf(context).scale(1);

          final columns = width >= 960
              ? 5
              : width >= 560
              ? 3
              : width >= 300
              ? 2
              : 1;

          if (textScale > 1.4) {
            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildAlbumCard(context, notifier, index),
                );
              }, childCount: notifier.items.length),
            );
          }

          return SliverGrid(
            delegate: SliverChildBuilderDelegate((context, index) {
              return _buildAlbumCard(context, notifier, index);
            }, childCount: notifier.items.length),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.58,
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlbumCard(
    BuildContext context,
    CatalogueNotifier notifier,
    int index,
  ) {
    final album = notifier.items[index];

    return AlbumCard(
      album: album,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AlbumDetailsScreen(album: album),
          ),
        );
      },
    );
  }

  Widget _buildError(BuildContext context) {
    final notifier = context.read<CatalogueNotifier>();
    final theme = Theme.of(context);
    final error = notifier.error;

    if (error == null) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 56,
              color: theme.colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              ApiErrorPresenter.title(error),
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(ApiErrorPresenter.message(error), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: notifier.retry,
              child: Text(ApiErrorPresenter.retryLabel(error)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, CatalogueNotifier notifier) {
    final error = notifier.error;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (error != null) ...[
            Text(ApiErrorPresenter.message(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
          ],
          if (notifier.isLoadingMore)
            const CircularProgressIndicator()
          else if (notifier.hasMore)
            OutlinedButton(
              onPressed: context.read<CatalogueNotifier>().loadMore,
              child: Text(
                notifier.error == null ? 'Explore More Records' : 'Retry',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, color: AppColors.gold, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Showing cached records',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Live data is unavailable. '
                  'Showing previously saved results.',
                ),
                TextButton(
                  onPressed: context.read<CatalogueNotifier>().retry,
                  child: const Text('Retry connection'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
