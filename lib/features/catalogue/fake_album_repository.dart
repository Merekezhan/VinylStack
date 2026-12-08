import '../../core/api/api_exception.dart';
import 'album.dart';
import 'album_repository.dart';
import 'albums_result.dart';
import 'artist.dart';
import 'release_group.dart';

class FakeAlbumRepository implements AlbumRepository {
  FakeAlbumRepository({this.failure, this.delay = Duration.zero});

  ApiException? failure;
  final Duration delay;

  static const _albums = <Album>[
    Album(
      id: 'fake-1',
      title: '25',
      artists: [Artist(id: 'artist-1', name: 'Adele')],
      releaseGroup: ReleaseGroup(
        id: 'group-1',
        title: '25',
        primaryType: 'Album',
      ),
      releaseDate: '2015-11-20',
      country: 'GB',
      packaging: 'Jewel Case',
      status: 'Official',
    ),
    Album(
      id: 'fake-2',
      title: 'Abbey Road',
      artists: [Artist(id: 'artist-2', name: 'The Beatles')],
      releaseDate: '1969-09-26',
      country: 'GB',
      status: 'Official',
    ),
    Album(
      id: 'fake-3',
      title: 'Rumours',
      artists: [Artist(id: 'artist-3', name: 'Fleetwood Mac')],
      releaseDate: '1977-02-04',
      country: 'US',
      status: 'Official',
    ),
    Album(
      id: 'fake-4',
      title: 'Born to Die',
      artists: [Artist(id: 'artist-4', name: 'Lana Del Rey')],
      releaseDate: '2012-01-27',
      country: 'US',
      status: 'Official',
    ),
    Album(
      id: 'fake-5',
      title: 'AM',
      artists: [Artist(id: 'artist-5', name: 'Arctic Monkeys')],
      releaseDate: '2013-09-09',
      country: 'GB',
      status: 'Official',
    ),
    Album(
      id: 'fake-6',
      title: 'Blonde',
      artists: [Artist(id: 'artist-6', name: 'Frank Ocean')],
      releaseDate: '2016-08-20',
      country: 'US',
      status: 'Official',
    ),
    Album(
      id: 'fake-7',
      title: 'After Hours',
      artists: [Artist(id: 'artist-7', name: 'The Weeknd')],
      releaseDate: '2020-03-20',
      status: 'Official',
    ),
    Album(
      id: 'fake-8',
      title: 'The Dark Side of the Moon',
      artists: [Artist(id: 'artist-8', name: 'Pink Floyd')],
      releaseDate: '1973-03-01',
      status: 'Official',
    ),
  ];

  Future<void> _prepare() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<AlbumsResult> search({
    required String query,
    int limit = 10,
    int offset = 0,
  }) async {
    await _prepare();

    final normalized = query.trim().toLowerCase();

    final matches = _albums.where((album) {
      return album.title.toLowerCase().contains(normalized) ||
          album.artistName.toLowerCase().contains(normalized);
    }).toList();

    return AlbumsResult(
      items: List.unmodifiable(matches.skip(offset).take(limit)),
      total: matches.length,
      offset: offset,
    );
  }

  @override
  Future<Album> getById(String id) async {
    await _prepare();

    return _albums.firstWhere(
      (album) => album.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }
}
