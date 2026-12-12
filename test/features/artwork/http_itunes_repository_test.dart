import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:vinylstack/core/api/api_client.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/core/storage/secure_store.dart';
import 'package:vinylstack/features/artwork/http_itunes_repository.dart';
import 'package:vinylstack/features/artwork/itunes_album.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> sampleAlbum() {
    return {
      'collectionId': 12345,
      'collectionName': '25',
      'artistName': 'Adele',
      'artworkUrl100': 'https://example.com/adele.jpg',
      'collectionViewUrl': 'https://music.apple.com/us/album/25/12345',
    };
  }

  http.Response successResponse() {
    return http.Response(
      jsonEncode({
        'resultCount': 1,
        'results': [sampleAlbum()],
      }),
      200,
    );
  }

  HttpItunesRepository createRepository(MockClient client) {
    final api = ApiClient(
      client,
      host: 'itunes.apple.com',
      secureStore: SecureStore(),
      requiresAuth: false,
    );

    addTearDown(api.close);

    return HttpItunesRepository(api);
  }

  group('ItunesAlbum model', () {
    test('parses valid album JSON', () {
      final album = ItunesAlbum.fromJson(sampleAlbum());

      expect(album.id, '12345');
      expect(album.title, '25');
      expect(album.artist, 'Adele');
      expect(album.artworkUrl, 'https://example.com/adele.jpg');
      expect(album.storeUrl, 'https://music.apple.com/us/album/25/12345');
    });

    test('rejects invalid artwork field', () {
      final json = sampleAlbum();
      json['artworkUrl100'] = 123;

      expect(
        () => ItunesAlbum.fromJson(json),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('artworkUrl100'),
          ),
        ),
      );
    });
  });

  group('HttpItunesRepository', () {
    test('search returns matching album data', () async {
      final repository = createRepository(
        MockClient((request) async {
          expect(request.url.host, 'itunes.apple.com');
          expect(request.url.path, '/search');
          expect(request.url.queryParameters['term'], 'Adele 25');
          expect(request.url.queryParameters['entity'], 'album');

          return successResponse();
        }),
      );

      final albums = await repository.search(title: '25', artist: 'Adele');

      expect(albums.length, 1);
      expect(albums.first.title, '25');
      expect(albums.first.artist, 'Adele');
    });

    test('returns empty list when no albums exist', () async {
      final repository = createRepository(
        MockClient((request) async {
          return http.Response('{"resultCount":0,"results":[]}', 200);
        }),
      );

      final albums = await repository.search(
        title: 'Unknown Album',
        artist: 'Unknown Artist',
      );

      expect(albums, isEmpty);
    });

    test('reuses cached search results', () async {
      var requests = 0;

      final repository = createRepository(
        MockClient((request) async {
          requests++;
          return successResponse();
        }),
      );

      await repository.search(title: '25', artist: 'Adele');

      await repository.search(title: '25', artist: 'Adele');

      expect(requests, 1);
    });

    test('normalizes cache keys', () async {
      var requests = 0;

      final repository = createRepository(
        MockClient((request) async {
          requests++;
          return successResponse();
        }),
      );

      await repository.search(title: '25', artist: 'Adele');

      await repository.search(title: ' 25 ', artist: ' ADELE ');

      expect(requests, 1);
    });

    test('different albums use separate cache entries', () async {
      var requests = 0;

      final repository = createRepository(
        MockClient((request) async {
          requests++;
          return successResponse();
        }),
      );

      await repository.search(title: '25', artist: 'Adele');

      await repository.search(title: '21', artist: 'Adele');

      expect(requests, 2);
    });

    test('concurrent searches share one request', () async {
      var requests = 0;

      final repository = createRepository(
        MockClient((request) async {
          requests++;
          return successResponse();
        }),
      );

      await Future.wait([
        repository.search(title: '25', artist: 'Adele'),
        repository.search(title: '25', artist: 'Adele'),
      ]);

      expect(requests, 1);
    });

    test('failed requests are removed from cache', () async {
      var requests = 0;

      final repository = createRepository(
        MockClient((request) async {
          requests++;

          if (requests == 1) {
            return http.Response('Server Error', 500);
          }

          return successResponse();
        }),
      );

      await expectLater(
        repository.search(title: '25', artist: 'Adele'),
        throwsA(isA<ServerException>()),
      );

      final albums = await repository.search(title: '25', artist: 'Adele');

      expect(albums.length, 1);
      expect(requests, 2);
    });

    test('offline error maps to NoConnectionException', () async {
      final repository = createRepository(
        MockClient((request) async {
          throw const SocketException('Offline');
        }),
      );

      await expectLater(
        repository.search(title: '25', artist: 'Adele'),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
