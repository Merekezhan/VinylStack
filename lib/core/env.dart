abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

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
