abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const itunesHost = 'itunes.apple.com';

  static const rouletteTrack = String.fromEnvironment(
    'ROULETTE_TRACK',
    defaultValue: 'audio/vinyl_evening.wav',
  );

  static const rouletteTrackTitle = String.fromEnvironment(
    'ROULETTE_TRACK_TITLE',
    defaultValue: 'Vinyl Evening',
  );

  static const rouletteTrackArtist = String.fromEnvironment(
    'ROULETTE_TRACK_ARTIST',
    defaultValue: 'Original instrumental',
  );

  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'musicbrainz.org',
  );

  static const collectionHost = String.fromEnvironment(
    'COLLECTION_HOST',
    defaultValue: '6b17fa08130972d84bdcdca5.mockapi.io',
  );

  static const artworkHost = String.fromEnvironment(
    'ARTWORK_HOST',
    defaultValue: 'coverartarchive.org',
  );

  static const useFakes = bool.fromEnvironment('USE_FAKES', defaultValue: true);

  static const host = collectionHost;

  static const collectionPath = '/api/v1/albums';

  static const cataloguePath = '/ws/2/release/';
}
