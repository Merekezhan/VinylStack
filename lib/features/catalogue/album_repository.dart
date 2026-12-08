import 'album.dart';
import 'albums_result.dart';

abstract interface class AlbumRepository {
  Future<AlbumsResult> search({
    required String query,
    int limit = 10,
    int offset = 0,
  });

  Future<Album> getById(String id);
}
