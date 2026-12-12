import '../../core/api/api_client.dart';
import '../../core/api/json_reader.dart';

import 'itunes_album.dart';
import 'itunes_repository.dart';

import 'dart:async';

class HttpItunesRepository implements ItunesRepository {
  HttpItunesRepository(this._api);

  final ApiClient _api;

  final Map<String, Future<List<ItunesAlbum>>> _cache = {};

  @override
  Future<List<ItunesAlbum>> search({
    required String title,
    required String artist,
  }) async {
    final key =
        '${artist.trim().toLowerCase()}|'
        '${title.trim().toLowerCase()}';

    final request = _cache.putIfAbsent(
      key,
      () => _fetch(title: title, artist: artist),
    );

    try {
      return await request;
    } catch (_) {
      if (identical(_cache[key], request)) {
        unawaited(_cache.remove(key));
      }
      rethrow;
    }
  }

  Future<List<ItunesAlbum>> _fetch({
    required String title,
    required String artist,
  }) async {
    final response = await _api.get(
      '/search',
      query: {
        'term': '$artist $title',
        'entity': 'album',
        'limit': '10',
        'country': 'US',
      },
    );

    final reader = JsonReader({'response': response}, 'itunes');

    final json = reader.object('response');
    final resultReader = JsonReader(json, 'itunes');
    final results = resultReader.list('results');

    return List.unmodifiable(
      results.whereType<Map<String, dynamic>>().map(ItunesAlbum.fromJson),
    );
  }
}
