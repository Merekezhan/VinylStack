import '../../core/api/json_reader.dart';

class ItunesAlbum {
  const ItunesAlbum({
    required this.id,
    required this.title,
    required this.artist,
    required this.artworkUrl,
    required this.storeUrl,
  });

  final String id;
  final String title;
  final String artist;
  final String artworkUrl;
  final String storeUrl;

  factory ItunesAlbum.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, 'itunes.album');

    return ItunesAlbum(
      id: reader.requiredValue<int>('collectionId').toString(),
      title: reader.string('collectionName'),
      artist: reader.string('artistName'),
      artworkUrl: reader.string('artworkUrl100'),
      storeUrl: reader.string('collectionViewUrl'),
    );
  }
}
