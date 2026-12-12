import 'package:http/http.dart' as http;

import '../env.dart';
import '../storage/secure_store.dart';
import 'api_client.dart';

abstract final class ApiClientFactory {
  static ApiClient catalogue(SecureStore secureStore) {
    return ApiClient(
      http.Client(),
      host: Env.catalogueHost,
      secureStore: secureStore,
      requiresAuth: false,
      userAgent: 'VinylStack/1.0.0 (https://github.com/Merekezhan/VinylStack)',
    );
  }

  static ApiClient collection(
    SecureStore secureStore, {
    Future<void> Function()? onUnauthorized,
  }) {
    return ApiClient(
      http.Client(),
      host: Env.collectionHost,
      secureStore: secureStore,
      requiresAuth: true,
      onUnauthorized: onUnauthorized,
    );
  }

  static ApiClient itunes(SecureStore secureStore) {
    return ApiClient(
      http.Client(),
      host: Env.itunesHost,
      secureStore: secureStore,
      requiresAuth: false,
    );
  }
}
