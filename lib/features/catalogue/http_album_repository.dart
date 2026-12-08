import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';

import 'album.dart';
import 'album_repository.dart';
import 'albums_result.dart';

class HttpAlbumRepository implements AlbumRepository {
  HttpAlbumRepository(this._api);

  final ApiClient _api;

  Future<void> _queue = Future<void>.value();

  final Stopwatch _clock = Stopwatch()..start();

  int _nextRequestAt = 0;

  Future<dynamic> _get(String path, {Map<String, String>? query}) {
    final request = _queue.then((_) async {
      final remaining = _nextRequestAt - _clock.elapsedMilliseconds;

      if (remaining > 0) {
        await Future<void>.delayed(Duration(milliseconds: remaining));
      }

      _nextRequestAt = _clock.elapsedMilliseconds + 1100;

      try {
        return await _api.get(path, query: query);
      } on ServerException catch (error) {
        if (error.statusCode != 503) {
          rethrow;
        }

        await Future<void>.delayed(const Duration(seconds: 3));

        return _api.get(path, query: query);
      }
    });

    _queue = request.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return request;
  }

  @override
  Future<AlbumsResult> search({
    required String query,
    int limit = 10,
    int offset = 0,
  }) async {
    final input = query.trim();

    final escaped = input.replaceAll('\\', '\\\\').replaceAll('"', '\\"');

    final searchQuery = input.isEmpty
        ? 'primarytype:album AND format:vinyl'
        : '(release:"$escaped" OR artist:"$escaped") '
              'AND primarytype:album AND format:vinyl';

    final response = await _get(
      Env.cataloguePath,
      query: {
        'query': searchQuery,
        'fmt': 'json',
        'limit': '$limit',
        'offset': '$offset',
      },
    );

    try {
      final json = response as Map<String, dynamic>;

      final releases = json['releases'] as List<dynamic>;

      final total = (json['count'] as num).toInt();

      final items = releases.map((value) {
        return Album.fromJson(value as Map<String, dynamic>);
      }).toList();

      return AlbumsResult(
        items: List.unmodifiable(items),
        total: total,
        offset: offset,
      );
    } on TypeError {
      throw const BadResponseException(
        'MusicBrainz releases: invalid field type.',
      );
    } on FormatException {
      throw const BadResponseException(
        'MusicBrainz releases: invalid JSON data.',
      );
    }
  }

  @override
  Future<Album> getById(String id) async {
    final response = await _get(
      '${Env.cataloguePath}$id',
      query: {'fmt': 'json', 'inc': 'artist-credits+release-groups'},
    );

    try {
      return Album.fromJson(response as Map<String, dynamic>);
    } on TypeError {
      throw const BadResponseException(
        'MusicBrainz release: invalid field type.',
      );
    } on FormatException {
      throw const BadResponseException(
        'MusicBrainz release: invalid JSON data.',
      );
    }
  }
}
