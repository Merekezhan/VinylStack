import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/features/catalogue/album.dart';
import 'package:vinylstack/features/catalogue/album_collection_info.dart';
import 'package:vinylstack/features/collection/collection_item.dart';
import 'package:vinylstack/features/collection/collection_status.dart';

void main() {
  const album = Album(
    id: 'release-001',
    title: '21',
    artists: [],
    releaseDate: '2011-01-24',
  );

  const item = CollectionItem(
    id: '1',
    releaseId: 'release-001',
    releaseGroupId: 'group-001',
    albumTitle: '21',
    artist: 'Adele',
    releaseYear: '2011',
    pressing: 'UK Edition',
    status: CollectionStatus.inRotation,
    rating: 5,
    review: 'Favorite album',
  );

  group('AlbumCollectionInfo', () {
    test('joins catalogue album with matching collection item', () {
      final result = AlbumCollectionInfo.join(album, [item]);

      expect(result.album, album);
      expect(result.collectionItem, item);
      expect(result.isInCollection, isTrue);
      expect(result.title, '21');
      expect(result.releaseYear, '2011');
    });

    test('returns personal collection information', () {
      final result = AlbumCollectionInfo.join(album, [item]);

      expect(result.status, CollectionStatus.inRotation);
      expect(result.rating, 5.0);
      expect(result.pressing, 'UK Edition');
      expect(result.review, 'Favorite album');
      expect(result.isOwned, isTrue);
      expect(result.isFavorite, isTrue);
    });

    test('handles empty collection', () {
      final result = AlbumCollectionInfo.join(album, []);

      expect(result.collectionItem, isNull);
      expect(result.isInCollection, isFalse);
      expect(result.isOwned, isFalse);
      expect(result.rating, isNull);
    });

    test('does not join unrelated releases', () {
      final unrelated = item.copyWith(releaseId: 'release-999');

      final result = AlbumCollectionInfo.join(album, [unrelated]);

      expect(result.isInCollection, isFalse);
      expect(result.collectionItem, isNull);
    });

    test('recognizes wishlist status', () {
      final wishlistItem = item.copyWith(status: CollectionStatus.wishlist);

      final result = AlbumCollectionInfo.join(album, [wishlistItem]);

      expect(result.isInCollection, isTrue);
      expect(result.isWishlist, isTrue);
      expect(result.isOwned, isFalse);
    });

    test('finds matching item among multiple records', () {
      final result = AlbumCollectionInfo.join(album, [
        item.copyWith(releaseId: 'other-release'),
        item,
      ]);

      expect(result.collectionItem, item);
    });

    test('does not join empty release identifiers', () {
      final result = AlbumCollectionInfo.join(album.copyWith(id: ''), [
        item.copyWith(releaseId: ''),
      ]);

      expect(result.isInCollection, isFalse);
    });
  });
}
