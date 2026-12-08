import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'collection_card.dart';
import 'collection_form_screen.dart';
import 'collection_item.dart';
import 'collection_notifier.dart';
import 'collection_status.dart';
import 'collection_summary.dart';
import '../statistics/statistics_screen.dart';
import '../../core/api/api_error_presenter.dart';
import '../../core/api/api_exception.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CollectionNotifier>();
    final items = notifier.filteredItems;

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(child: _buildHeader(context)),
          ),

          if (!notifier.isLoading && notifier.error == null)
            const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(child: CollectionSummary()),
            ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(child: _buildFilters(context, notifier)),
          ),

          if (notifier.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (notifier.isOffline ||
              (notifier.error != null && notifier.items.isEmpty))
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildError(context, notifier),
            )
          else ...[
            if (notifier.error != null)
              SliverToBoxAdapter(child: _buildError(context, notifier)),

            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmpty(context),
              )
            else
              _buildRecords(context, notifier, items),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final notifier = context.watch<CollectionNotifier>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR PERSONAL RECORD LIBRARY',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'My Collection',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Every record tells a story.'),
            ],
          ),
        ),
        const SizedBox(width: 8),

        IconButton(
          tooltip: 'Music Statistics',
          icon: const Icon(Icons.bar_chart_rounded),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const StatisticsScreen()),
            );
          },
        ),

        IconButton.filled(
          tooltip: 'Add a Record',
          onPressed:
              notifier.isLoading || notifier.isSaving || notifier.error != null
              ? null
              : () => _openForm(context),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, CollectionNotifier notifier) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: notifier.filter == null,
          onSelected: (_) {
            context.read<CollectionNotifier>().setFilter(null);
          },
        ),
        ...CollectionStatus.values.map((status) {
          return ChoiceChip(
            label: Text(status.label),
            selected: notifier.filter == status,
            onSelected: (_) {
              context.read<CollectionNotifier>().setFilter(status);
            },
          );
        }),
      ],
    );
  }

  Widget _buildRecords(
    BuildContext context,
    CollectionNotifier notifier,
    List<CollectionItem> items,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = items[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: CollectionCard(
              item: item,
              isBusy: !notifier.canModify,
              onEdit: () => _openForm(context, item: item),
              onDelete: () => _confirmDelete(context, item),
            ),
          );
        }, childCount: items.length),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final notifier = context.read<CollectionNotifier>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.album_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No records found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              notifier.filter == null
                  ? 'Start building your vinyl collection.'
                  : 'No records match this filter.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: notifier.isSaving
                  ? null
                  : () {
                      if (notifier.filter != null) {
                        notifier.setFilter(null);
                      } else {
                        _openForm(context);
                      }
                    },
              child: Text(
                notifier.filter == null ? 'Add a Record' : 'Show all records',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, CollectionNotifier notifier) {
    final theme = Theme.of(context);
    final offline = notifier.isOffline;
    final error = notifier.error;

    if (error == null) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    offline ? Icons.wifi_off_rounded : Icons.error_outline,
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
                  Text(
                    ApiErrorPresenter.message(error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          error is BadResponseException
                              ? ApiErrorPresenter.message(error)
                              : error.message,
                        ),
                        const SizedBox(height: 6),
                        Text(notifier.lastError ?? 'Unknown error'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: notifier.isLoading || notifier.isSaving
                          ? null
                          : notifier.retry,
                      icon: const Icon(Icons.refresh),
                      label: Text(ApiErrorPresenter.retryLabel(error)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {CollectionItem? item}) async {
    final draft =
        item ??
        const CollectionItem(
          id: '',
          releaseId: '',
          releaseGroupId: '',
          albumTitle: '',
          artist: '',
          releaseYear: '',
          pressing: '',
          status: CollectionStatus.inRotation,
        );

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CollectionFormScreen(item: draft)),
    );

    if (!context.mounted || saved != true) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(item == null ? 'Record added!' : 'Record updated!'),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, CollectionItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Record?'),
          content: Text(
            'Remove "${item.albumTitle}" '
            'from your collection?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final notifier = context.read<CollectionNotifier>();
    final deleted = await notifier.delete(item.id);

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Record deleted.'
              : notifier.error?.message ?? 'Could not delete record.',
        ),
      ),
    );
  }
}
