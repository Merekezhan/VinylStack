import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/collection/collection_item.dart';
import 'package:vinylstack/features/collection/collection_status.dart';

void main() {
  Map<String, dynamic> sampleJson() {
    return {
      'id': '2',
      'releaseId': 'release-1',
      'releaseGroupId': 'group-1',
      'albumTitle': '25',
      'artist': 'Adele',
      'releaseYear': '2015',
      'pressing': 'UK Edition',
      'status': 'in_rotation',
      'rating': 5,
      'boughtAt': '2026-12-08',
      'review': 'Amazing album.',
      'coverUrl': null,
      'createdAt': 1700000000,
    };
  }

  group('CollectionItem model', () {
    test('parses valid JSON correctly', () {
      final item = CollectionItem.fromJson(sampleJson());

      expect(item.id, '2');
      expect(item.albumTitle, '25');
      expect(item.artist, 'Adele');
      expect(item.rating, 5.0);
      expect(item.status, CollectionStatus.inRotation);
      expect(item.boughtAt?.year, 2026);
    });

    test('rejects invalid rating type', () {
      final json = sampleJson();
      json['rating'] = 'five';

      expect(
        () => CollectionItem.fromJson(json),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('collection.rating'),
          ),
        ),
      );
    });

    test('handles nullable fields', () {
      final json = sampleJson();
      json['rating'] = null;
      json['boughtAt'] = null;
      json['review'] = null;

      final item = CollectionItem.fromJson(json);

      expect(item.rating, isNull);
      expect(item.boughtAt, isNull);
      expect(item.review, isNull);
      expect(item.isFavorite, isFalse);
    });

    test('wishlist item is not owned', () {
      final item = CollectionItem.fromJson(sampleJson())
          .copyWith(status: CollectionStatus.wishlist);

      expect(item.isWishlist, isTrue);
      expect(item.isOwned, isFalse);
    });

    test('rating of four or above is favorite', () {
      final item = CollectionItem.fromJson(sampleJson());

      expect(item.copyWith(rating: 4).isFavorite, isTrue);
      expect(item.copyWith(rating: 3).isFavorite, isFalse);
    });

    test('parses numeric timestamp correctly', () {
      final item = CollectionItem.fromJson(sampleJson());

      expect(
        item.createdAt,
        DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true),
      );
    });

    test('JSON round-trip preserves data', () {
      final item = CollectionItem.fromJson(sampleJson());
      final restored = CollectionItem.fromJson(item.toJson());

      expect(restored.toJson(), item.toJson());
    });

    test('copyWith preserves original item', () {
      final original = CollectionItem.fromJson(sampleJson());
      final updated = original.copyWith(rating: 3);

      expect(original.rating, 5.0);
      expect(updated.rating, 3.0);
    });

    test('copyWith can clear nullable values', () {
      final item = CollectionItem.fromJson(sampleJson());

      final updated = item.copyWith(clearRating: true, clearReview: true);

      expect(updated.rating, isNull);
      expect(updated.review, isNull);
    });
  });

  group('CollectionStatus', () {
    test('parses all supported statuses', () {
      for (final status in CollectionStatus.values) {
        expect(CollectionStatus.fromJson(status.value), status);
      }
    });

    test('rejects unknown status', () {
      expect(
        () => CollectionStatus.fromJson('invalid'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
