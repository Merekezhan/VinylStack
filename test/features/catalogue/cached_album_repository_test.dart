import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/core/storage/catalogue_cache.dart';
import 'package:vinylstack/features/catalogue/cached_album_repository.dart';
import 'package:vinylstack/features/catalogue/fake_album_repository.dart';

class MemoryCatalogueCache implements CatalogueCache {
  final Map<String, String> data = {};

  @override
  Future<void> save(String key, Map<String, dynamic> value) async {
    data[key] = jsonEncode(value);
  }

  @override
  Future<Map<String, dynamic>?> read(String key) async {
    final raw = data[key];

    if (raw == null) {
      return null;
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Future<void> clear() async {
    data.clear();
  }
}

void main() {
  late FakeAlbumRepository remote;
  late MemoryCatalogueCache cache;
  late CachedAlbumRepository repository;

  setUp(() {
    remote = FakeAlbumRepository();
    cache = MemoryCatalogueCache();

    repository = CachedAlbumRepository(remote, cache);
  });

  group('CachedAlbumRepository', () {
    test('successful search saves data to cache', () async {
      final result = await repository.search(query: 'Adele');

      final stored = await cache.read('search_adele_10_0');

      expect(result.items, isNotEmpty);
      expect(result.isStale, isFalse);
      expect(stored, isNotNull);
      expect(stored?['total'], result.total);
      expect(stored?['savedAt'], isNotNull);
    });

    test('offline search returns cached albums', () async {
      final online = await repository.search(query: 'Adele');

      remote.failure = const NoConnectionException();

      final offline = await repository.search(query: 'Adele');

      expect(offline.items.first.id, online.items.first.id);

      expect(offline.items.first.title, online.items.first.title);

      expect(offline.isStale, isTrue);
    });

    test('offline without cache throws exception', () async {
      remote.failure = const NoConnectionException();

      await expectLater(
        repository.search(query: 'Unknown'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('cached result is marked as stale', () async {
      final fresh = await repository.search(query: 'Adele');

      expect(fresh.isStale, isFalse);

      remote.failure = const NoConnectionException();

      final cached = await repository.search(query: 'Adele');

      expect(cached.isStale, isTrue);
    });

    test('different queries have separate caches', () async {
      await repository.search(query: 'Adele');
      await repository.search(query: 'Beatles');

      remote.failure = const NoConnectionException();

      final adele = await repository.search(query: 'Adele');

      final beatles = await repository.search(query: 'Beatles');

      expect(adele.items.first.title, '25');
      expect(beatles.items.first.title, 'Abbey Road');
      expect(cache.data.length, 2);
    });

    test('503 response returns cached data', () async {
      await repository.search(query: 'Adele');

      remote.failure = ServerException(503);

      final result = await repository.search(query: 'Adele');

      expect(result.items, isNotEmpty);
      expect(result.isStale, isTrue);
    });

    test('connection recovery refreshes cached data', () async {
      await repository.search(query: 'Adele');

      remote.failure = const NoConnectionException();

      final offline = await repository.search(query: 'Adele');

      expect(offline.isStale, isTrue);

      await cache.save('search_adele_10_0', {
        'items': [],
        'total': 0,
        'offset': 0,
      });

      remote.failure = null;

      final recovered = await repository.search(query: 'Adele');

      final stored = await cache.read('search_adele_10_0');

      expect(recovered.isStale, isFalse);
      expect(recovered.items, isNotEmpty);
      expect(stored?['total'], recovered.total);
      expect(stored?['savedAt'], isNotNull);
    });

    test('corrupted cache preserves network exception', () async {
      cache.data['search_adele_10_0'] = 'invalid JSON';

      remote.failure = const NoConnectionException();

      await expectLater(
        repository.search(query: 'Adele'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('album details can be loaded from cache', () async {
      final online = await repository.getById('fake-1');

      remote.failure = const NoConnectionException();

      final offline = await repository.getById('fake-1');

      expect(offline.id, online.id);
      expect(offline.title, online.title);
      expect(offline.artistName, 'Adele');
      expect(offline.releaseGroup?.id, 'group-1');
      expect(offline.releaseYear, '2015');
    });

    test('pagination pages are cached separately', () async {
      await repository.search(query: '', limit: 2, offset: 0);

      await repository.search(query: '', limit: 2, offset: 2);

      remote.failure = const NoConnectionException();

      final firstPage = await repository.search(query: '', limit: 2, offset: 0);

      final secondPage = await repository.search(
        query: '',
        limit: 2,
        offset: 2,
      );

      expect(firstPage.items.length, 2);
      expect(secondPage.items.length, 2);

      expect(firstPage.offset, 0);
      expect(secondPage.offset, 2);

      expect(firstPage.items.first.id, 'fake-1');
      expect(secondPage.items.first.id, 'fake-3');

      expect(firstPage.isStale, isTrue);
      expect(secondPage.isStale, isTrue);
    });
  });
}
