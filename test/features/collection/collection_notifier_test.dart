import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/collection/collection_item.dart';
import 'package:vinylstack/features/collection/collection_notifier.dart';
import 'package:vinylstack/features/collection/collection_status.dart';
import 'package:vinylstack/features/collection/fake_collection_repository.dart';

void main() {
  late FakeCollectionRepository repository;
  late CollectionNotifier notifier;

  setUp(() {
    repository = FakeCollectionRepository();
    notifier = CollectionNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  group('CollectionNotifier', () {
    test('loads collection successfully', () async {
      await notifier.load();

      expect(notifier.totalCount, 3);
      expect(notifier.error, isNull);
      expect(notifier.isLoading, isFalse);
    });

    test('handles no internet connection', () async {
      repository.failure = const NoConnectionException();

      await notifier.load();

      expect(notifier.items, isEmpty);
      expect(notifier.error, isA<NoConnectionException>());
    });

    test('retry restores collection', () async {
      repository.failure = const ServerException(500);

      await notifier.load();

      repository.failure = null;

      await notifier.retry();

      expect(notifier.totalCount, 3);
      expect(notifier.error, isNull);
    });

    test('filters wishlist records', () async {
      await notifier.load();

      notifier.setFilter(CollectionStatus.wishlist);

      expect(notifier.filteredItems.length, 1);
      expect(notifier.filteredItems.first.albumTitle, 'Rumours');
    });

    test('calculates collection statistics', () async {
      await notifier.load();

      expect(notifier.totalCount, 3);
      expect(notifier.ownedCount, 2);
      expect(notifier.wishlistCount, 1);
      expect(notifier.favoriteCount, 2);
      expect(notifier.averageRating, 4.5);
    });

    test('sorts albums by title', () async {
      await notifier.load();

      final titles = notifier.filteredItems
          .map((item) => item.albumTitle)
          .toList();

      expect(titles, ['25', 'AM', 'Rumours']);
    });

    test('creates a new collection item', () async {
      await notifier.load();

      const draft = CollectionItem(
        id: '',
        releaseId: 'fake-2',
        releaseGroupId: '',
        albumTitle: 'Abbey Road',
        artist: 'The Beatles',
        releaseYear: '1969',
        pressing: 'Original Edition',
        status: CollectionStatus.wishlist,
      );

      final saved = await notifier.create(draft);

      expect(saved?.id, '4');
      expect(notifier.totalCount, 4);
      expect(notifier.wishlistCount, 2);
    });

    test('updates an existing item', () async {
      await notifier.load();

      final original = notifier.items.first;

      final updated = original.copyWith(
        rating: 3,
        status: CollectionStatus.archived,
      );

      final saved = await notifier.update(updated);

      expect(saved?.rating, 3.0);
      expect(notifier.items.first.status, CollectionStatus.archived);
    });

    test('deletes an existing item', () async {
      await notifier.load();

      final result = await notifier.delete('1');

      expect(result, isTrue);
      expect(notifier.totalCount, 2);
      expect(notifier.items.any((item) => item.id == '1'), isFalse);
    });

    test('handles failed delete', () async {
      await notifier.load();

      final result = await notifier.delete('999');

      expect(result, isFalse);
      expect(notifier.error, isA<NotFoundException>());
      expect(notifier.totalCount, 3);
    });
    test('exposes offline state and last error', () async {
      repository.failure = const NoConnectionException();

      await notifier.load();

      expect(notifier.isOffline, isTrue);
      expect(notifier.lastError, 'No internet connection.');
      expect(notifier.canModify, isFalse);
      expect(notifier.isLoading, isFalse);
    });

    test('retry restores collection after offline error', () async {
      repository.failure = const NoConnectionException();

      await notifier.load();

      expect(notifier.isOffline, isTrue);

      repository.failure = null;

      await notifier.retry();

      expect(notifier.isOffline, isFalse);
      expect(notifier.lastError, isNull);
      expect(notifier.canModify, isTrue);
      expect(notifier.totalCount, 3);
    });

    test('failed offline create does not add a record', () async {
      await notifier.load();

      final originalCount = notifier.totalCount;

      final draft = notifier.items.first.copyWith(
        id: '',
        releaseId: 'offline-test',
      );

      repository.failure = const NoConnectionException();

      final saved = await notifier.create(draft);

      expect(saved, isNull);
      expect(notifier.totalCount, originalCount);
      expect(notifier.isOffline, isTrue);
      expect(notifier.canModify, isFalse);
    });

    test('failed offline update preserves original record', () async {
      await notifier.load();

      final original = notifier.items.first;

      repository.failure = const NoConnectionException();

      final saved = await notifier.update(original.copyWith(rating: 1));

      expect(saved, isNull);
      expect(notifier.items.first.rating, original.rating);
      expect(notifier.isOffline, isTrue);
      expect(notifier.canModify, isFalse);
    });

    test('failed offline delete preserves record', () async {
      await notifier.load();

      final originalCount = notifier.totalCount;
      final id = notifier.items.first.id;

      repository.failure = const NoConnectionException();

      final deleted = await notifier.delete(id);

      expect(deleted, isFalse);
      expect(notifier.totalCount, originalCount);
      expect(notifier.items.any((item) => item.id == id), isTrue);
      expect(notifier.isOffline, isTrue);
      expect(notifier.canModify, isFalse);

      repository.failure = null;

      // Writes remain blocked until collection is refreshed.
      expect(await notifier.delete(id), isFalse);

      await notifier.retry();

      expect(notifier.canModify, isTrue);
      expect(await notifier.delete(id), isTrue);
    });
  });
}
