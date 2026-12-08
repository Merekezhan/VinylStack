import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/catalogue/album.dart';
import 'package:vinylstack/features/catalogue/artist.dart';
import 'package:vinylstack/features/catalogue/release_group.dart';

void main() {
  Map<String, dynamic> sampleJson() {
    return {
      'id': 'release-1',
      'title': '25',
      'date': '2015-11-20',
      'country': 'GB',
      'packaging': 'Jewel Case',
      'status': 'Official',
      'artist-credit': [
        {
          'artist': {'id': 'artist-1', 'name': 'Adele'},
        },
      ],
      'release-group': {
        'id': 'group-1',
        'title': '25',
        'primary-type': 'Album',
      },
    };
  }

  group('Album model', () {
    test('parses nested JSON correctly', () {
      final album = Album.fromJson(sampleJson());

      expect(album.id, 'release-1');
      expect(album.title, '25');
      expect(album.artistName, 'Adele');
      expect(album.releaseYear, '2015');
      expect(album.releaseGroup?.primaryType, 'Album');
    });

    test('rejects invalid title type', () {
      final json = sampleJson();
      json['title'] = 123;

      expect(
        () => Album.fromJson(json),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('album.title'),
          ),
        ),
      );
    });

    test('handles missing nullable fields', () {
      final album = Album.fromJson({
        'id': 'release-2',
        'title': 'Unknown Album',
      });

      expect(album.releaseDate, isNull);
      expect(album.releaseGroup, isNull);
      expect(album.coverUrl, isNull);
      expect(album.releaseYear, 'Unknown');
      expect(album.artistName, 'Unknown Artist');
    });

    test('JSON round-trip preserves data', () {
      final album = Album.fromJson(sampleJson());
      final restored = Album.fromJson(album.toJson());

      expect(restored.toJson(), album.toJson());
    });

    test('copyWith does not modify original album', () {
      final original = Album.fromJson(sampleJson());
      final updated = original.copyWith(title: 'New Title');

      expect(original.title, '25');
      expect(updated.title, 'New Title');
    });
  });

  group('Artist model', () {
    test('parses valid artist JSON', () {
      final artist = Artist.fromJson({'id': 'artist-1', 'name': 'Adele'});

      expect(artist.name, 'Adele');
      expect(artist.disambiguation, isNull);
    });

    test('rejects invalid artist name type', () {
      expect(
        () => Artist.fromJson({'id': 'artist-1', 'name': 100}),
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

  group('ReleaseGroup model', () {
    test('parses valid release group JSON', () {
      final group = ReleaseGroup.fromJson({
        'id': 'group-1',
        'title': '25',
        'primary-type': 'Album',
      });

      expect(group.title, '25');
      expect(group.primaryType, 'Album');
    });

    test('rejects invalid release group ID type', () {
      expect(
        () => ReleaseGroup.fromJson({'id': 123, 'title': '25'}),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            contains('release-group.id'),
          ),
        ),
      );
    });
  });
}
