import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/catalogue/catalogue_notifier.dart';
import 'package:vinylstack/features/catalogue/fake_album_repository.dart';

void main() {
  late FakeAlbumRepository repository;
  late CatalogueNotifier notifier;

  setUp(() {
    repository = FakeAlbumRepository();
    notifier = CatalogueNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  group('CatalogueNotifier', () {
    test('loads first page successfully', () async {
      await notifier.load();

      expect(notifier.items.length, 6);
      expect(notifier.isLoading, isFalse);
      expect(notifier.error, isNull);
      expect(notifier.hasMore, isTrue);
    });

    test('handles no internet connection', () async {
      repository.failure = const NoConnectionException();

      await notifier.load();

      expect(notifier.items, isEmpty);
      expect(notifier.isLoading, isFalse);
      expect(notifier.error, isA<NoConnectionException>());
    });

    test('retry restores data after error', () async {
      repository.failure = const ServerException(500);

      await notifier.load();

      expect(notifier.error, isA<ServerException>());

      repository.failure = null;

      await notifier.retry();

      expect(notifier.error, isNull);
      expect(notifier.items.length, 6);
    });

    test('pagination loads remaining albums', () async {
      await notifier.load();
      await notifier.loadMore();

      expect(notifier.items.length, 8);
      expect(notifier.hasMore, isFalse);
      expect(notifier.isLoadingMore, isFalse);
    });

    test('search returns matching albums', () async {
      notifier.setQuery('Adele');

      await notifier.load();

      expect(notifier.items.length, 1);
      expect(notifier.items.first.title, '25');
      expect(notifier.items.first.artistName, 'Adele');
    });

    test('unknown search returns empty state', () async {
      notifier.setQuery('unknown-album-123');

      await notifier.load();

      expect(notifier.items, isEmpty);
      expect(notifier.isEmpty, isTrue);
      expect(notifier.error, isNull);
    });

    test('loading state changes during request', () async {
      final request = notifier.load();

      expect(notifier.isLoading, isTrue);

      await request;

      expect(notifier.isLoading, isFalse);
    });
  });
}
