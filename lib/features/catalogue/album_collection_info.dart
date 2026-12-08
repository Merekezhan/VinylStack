import '../collection/collection_item.dart';
import '../collection/collection_status.dart';
import 'album.dart';

class AlbumCollectionInfo {
  const AlbumCollectionInfo._({
    required this.album,
    required this.collectionItem,
  });

  final Album album;
  final CollectionItem? collectionItem;

  factory AlbumCollectionInfo.join(
    Album album,
    Iterable<CollectionItem> items,
  ) {
    CollectionItem? matchedItem;

    for (final item in items) {
      if (album.id.isNotEmpty && item.releaseId == album.id) {
        matchedItem = item;
        break;
      }
    }

    return AlbumCollectionInfo._(album: album, collectionItem: matchedItem);
  }

  bool get isInCollection => collectionItem != null;

  bool get isOwned => collectionItem?.isOwned ?? false;

  bool get isWishlist => collectionItem?.isWishlist ?? false;

  bool get isFavorite => collectionItem?.isFavorite ?? false;

  CollectionStatus? get status => collectionItem?.status;

  double? get rating => collectionItem?.rating;

  String? get pressing => collectionItem?.pressing;

  String? get review => collectionItem?.review;

  DateTime? get boughtAt => collectionItem?.boughtAt;

  String get title => album.title;

  String get artistName => album.artistName;

  String get releaseYear => album.releaseYear;
}
