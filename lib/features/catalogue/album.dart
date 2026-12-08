import '../../core/api/json_reader.dart';
import 'artist.dart';
import 'release_group.dart';

class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artists,
    this.releaseGroup,
    this.releaseDate,
    this.country,
    this.packaging,
    this.status,
  });

  final String id;
  final String title;
  final List<Artist> artists;
  final ReleaseGroup? releaseGroup;
  final String? releaseDate;
  final String? country;
  final String? packaging;
  final String? status;

  factory Album.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, 'album');

    final credits = reader.optionalList('artist-credit') ?? [];

    final group = reader.optionalObject('release-group');

    final artists = <Artist>[];

    for (var index = 0; index < credits.length; index++) {
      final credit = credits[index];

      if (credit is! Map<String, dynamic>) {
        reader.invalid('artist-credit[$index]', 'JSON object', credit);
      }

      final creditReader = JsonReader(credit, 'album.artist-credit[$index]');

      artists.add(Artist.fromJson(creditReader.object('artist')));
    }

    return Album(
      id: reader.string('id'),
      title: reader.string('title'),
      artists: List.unmodifiable(artists),
      releaseGroup: group == null ? null : ReleaseGroup.fromJson(group),
      releaseDate: reader.optionalString('date'),
      country: reader.optionalString('country'),
      packaging: reader.optionalString('packaging'),
      status: reader.optionalString('status'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist-credit': artists
          .map((artist) => {'artist': artist.toJson()})
          .toList(),
      'release-group': releaseGroup?.toJson(),
      'date': releaseDate,
      'country': country,
      'packaging': packaging,
      'status': status,
    };
  }

  String get artistName {
    if (artists.isEmpty) {
      return 'Unknown Artist';
    }

    return artists.map((artist) => artist.name).join(', ');
  }

  String get releaseYear {
    final date = releaseDate;

    if (date == null || date.length < 4) {
      return 'Unknown';
    }

    return date.substring(0, 4);
  }

  String? get coverUrl {
    final groupId = releaseGroup?.id;

    if (groupId == null) {
      return null;
    }

    return 'https://coverartarchive.org/'
        'release-group/$groupId/front-500';
  }

  Album copyWith({
    String? id,
    String? title,
    List<Artist>? artists,
    ReleaseGroup? releaseGroup,
    String? releaseDate,
    String? country,
    String? packaging,
    String? status,
  }) {
    return Album(
      id: id ?? this.id,
      title: title ?? this.title,
      artists: List.unmodifiable(artists ?? this.artists),
      releaseGroup: releaseGroup ?? this.releaseGroup,
      releaseDate: releaseDate ?? this.releaseDate,
      country: country ?? this.country,
      packaging: packaging ?? this.packaging,
      status: status ?? this.status,
    );
  }
}
