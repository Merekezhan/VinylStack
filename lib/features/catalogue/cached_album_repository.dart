import '../../core/api/api_exception.dart';
import '../../core/storage/catalogue_cache.dart';

import 'album.dart';
import 'album_repository.dart';
import 'albums_result.dart';

class CachedAlbumRepository implements AlbumRepository {
  CachedAlbumRepository(this._remote, this._cache);

  final AlbumRepository _remote;
  final CatalogueCache _cache;

  String _searchKey(String query, int limit, int offset) {
    return 'search_${query.trim().toLowerCase()}'
        '_${limit}_$offset';
  }

  @override
  Future<AlbumsResult> search({
    required String query,
    int limit = 10,
    int offset = 0,
  }) async {
    final key = _searchKey(query, limit, offset);

    try {
      final result = await _remote.search(
        query: query,
        limit: limit,
        offset: offset,
      );

      await _saveSafely(key, {
        'items': result.items.map((album) => album.toJson()).toList(),
        'total': result.total,
        'offset': result.offset,
        'savedAt': DateTime.now().toIso8601String(),
      });

      return result;
    } on NoConnectionException {
      final cached = await _readSearch(key);

      if (cached != null) {
        return cached;
      }

      rethrow;
    } on ServerException catch (error) {
      if (error.statusCode != 503) {
        rethrow;
      }

      final cached = await _readSearch(key);

      if (cached != null) {
        return cached;
      }

      rethrow;
    }
  }

  @override
  Future<Album> getById(String id) async {
    final key = 'album_$id';

    try {
      final album = await _remote.getById(id);

      await _saveSafely(key, album.toJson());

      return album;
    } on NoConnectionException {
      final cached = await _readAlbum(key);

      if (cached != null) {
        return cached;
      }

      rethrow;
    } on ServerException catch (error) {
      if (error.statusCode != 503) {
        rethrow;
      }

      final cached = await _readAlbum(key);

      if (cached != null) {
        return cached;
      }

      rethrow;
    }
  }

  Future<AlbumsResult?> _readSearch(String key) async {
    try {
      final json = await _cache.read(key);

      if (json == null) {
        return null;
      }

      final items = (json['items'] as List<dynamic>)
          .map((item) => Album.fromJson(item as Map<String, dynamic>))
          .toList();

      return AlbumsResult(
        items: List.unmodifiable(items),
        total: (json['total'] as num).toInt(),
        offset: (json['offset'] as num).toInt(),
        isStale: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<Album?> _readAlbum(String key) async {
    try {
      final json = await _cache.read(key);

      if (json == null) {
        return null;
      }

      return Album.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSafely(String key, Map<String, dynamic> data) async {
    try {
      await _cache.save(key, data);
    } catch (_) {
      // Fresh API data remains available
      // even if local caching fails.
    }
  }
}
