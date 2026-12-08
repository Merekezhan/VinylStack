import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/core/api/json_reader.dart';
import 'package:vinylstack/features/catalogue/album.dart';

void main() {
  group('JsonReader', () {
    test('reads required string', () {
      const reader = JsonReader({'title': '25'}, 'album');

      expect(reader.string('title'), '25');
    });

    test('reports exact field for wrong type', () {
      const reader = JsonReader({'title': 123}, 'album');

      expect(
        () => reader.string('title'),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('album.title'),
          ),
        ),
      );
    });

    test('reports missing required field', () {
      const reader = JsonReader({}, 'album');

      expect(
        () => reader.string('id'),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('album.id'),
          ),
        ),
      );
    });

    test('allows nullable optional string', () {
      const reader = JsonReader({'country': null}, 'album');

      expect(reader.optionalString('country'), isNull);
      expect(reader.optionalString('packaging'), isNull);
    });

    test('converts integer rating to double', () {
      const reader = JsonReader({'rating': 5}, 'collection');

      final rating = reader.optionalDouble('rating');

      expect(rating, isA<double>());
      expect(rating, 5.0);
    });

    test('rejects invalid numeric field', () {
      const reader = JsonReader({'rating': 'five'}, 'collection');

      expect(
        () => reader.optionalDouble('rating'),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('collection.rating'),
          ),
        ),
      );
    });

    test('reads nested JSON object', () {
      const reader = JsonReader({
        'artist': {'name': 'Adele'},
      }, 'album');

      expect(reader.object('artist')['name'], 'Adele');
    });

    test('rejects invalid list type', () {
      const reader = JsonReader({'artist-credit': 'invalid'}, 'album');

      expect(
        () => reader.list('artist-credit'),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('album.artist-credit'),
          ),
        ),
      );
    });

    test('reads ISO date', () {
      const reader = JsonReader({'boughtAt': '2026-11-10'}, 'collection');

      expect(reader.optionalDate('boughtAt'), DateTime(2026, 11, 10));
    });

    test('reads Unix timestamp in seconds', () {
      const reader = JsonReader({'createdAt': 1700000000}, 'collection');

      expect(
        reader.optionalDate('createdAt'),
        DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true),
      );
    });

    test('reports invalid date field', () {
      const reader = JsonReader({'boughtAt': 'not-a-date'}, 'collection');

      expect(
        () => reader.optionalDate('boughtAt'),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('collection.boughtAt'),
          ),
        ),
      );
    });

    test('reports wrong nested artist field', () {
      final json = <String, dynamic>{
        'id': 'release-1',
        'title': '25',
        'artist-credit': [
          {
            'artist': {'id': 'artist-1', 'name': 123},
          },
        ],
      };

      expect(
        () => Album.fromJson(json),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('artist.name'),
          ),
        ),
      );
    });
  });
}
