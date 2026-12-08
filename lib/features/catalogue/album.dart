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
    final credits = json['artist-credit'] as List<dynamic>? ?? [];

    final group = json['release-group'] as Map<String, dynamic>?;

    return Album(
      id: json['id'] as String,
      title: json['title'] as String,
      artists: List.unmodifiable(
        credits.map((credit) {
          final data = credit as Map<String, dynamic>;

          return Artist.fromJson(data['artist'] as Map<String, dynamic>);
        }),
      ),
      releaseGroup: group == null ? null : ReleaseGroup.fromJson(group),
      releaseDate: json['date'] as String?,
      country: json['country'] as String?,
      packaging: json['packaging'] as String?,
      status: json['status'] as String?,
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
