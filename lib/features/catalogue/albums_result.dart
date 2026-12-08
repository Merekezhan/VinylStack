import 'album.dart';

class AlbumsResult {
  const AlbumsResult({
    required this.items,
    required this.total,
    required this.offset,
    this.isStale = false,
  });

  final List<Album> items;
  final int total;
  final int offset;
  final bool isStale;

  bool get hasMore {
    return offset + items.length < total;
  }
}
