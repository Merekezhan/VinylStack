import 'itunes_album.dart';

abstract interface class ItunesRepository {
  Future<List<ItunesAlbum>> search({
    required String title,
    required String artist,
  });
}
