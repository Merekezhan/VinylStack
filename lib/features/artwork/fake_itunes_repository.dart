import 'itunes_album.dart';
import 'itunes_repository.dart';

class FakeItunesRepository implements ItunesRepository {
  @override
  Future<List<ItunesAlbum>> search({
    required String title,
    required String artist,
  }) async {
    return const [];
  }
}
