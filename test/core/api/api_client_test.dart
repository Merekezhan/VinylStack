import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:vinylstack/core/api/api_client.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/core/storage/secure_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ApiClient createClient(MockClient mockClient) {
    final api = ApiClient(
      mockClient,
      host: 'example.com',
      secureStore: SecureStore(),
      requiresAuth: false,
    );

    addTearDown(api.close);
    return api;
  }

  group('ApiClient', () {
    test('GET returns decoded JSON', () async {
      final api = createClient(
        MockClient((request) async {
          return http.Response('{"title":"25","artist":"Adele"}', 200);
        }),
      );

      final result = await api.get('/albums');

      expect(result['title'], '25');
      expect(result['artist'], 'Adele');
    });

    test('404 maps to NotFoundException', () async {
      final api = createClient(
        MockClient((request) async {
          return http.Response('Not Found', 404);
        }),
      );

      await expectLater(
        api.get('/albums/999'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('500 maps to ServerException', () async {
      final api = createClient(
        MockClient((request) async {
          return http.Response('Server Error', 500);
        }),
      );

      await expectLater(
        api.get('/albums'),
        throwsA(
          isA<ServerException>().having(
            (error) => error.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    test('SocketException maps to NoConnectionException', () async {
      final api = createClient(
        MockClient((request) async {
          throw const SocketException('Offline');
        }),
      );

      await expectLater(
        api.get('/albums'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('Invalid JSON maps to BadResponseException', () async {
      final api = createClient(
        MockClient((request) async {
          return http.Response('Invalid JSON', 200);
        }),
      );

      await expectLater(
        api.get('/albums'),
        throwsA(isA<BadResponseException>()),
      );
    });

    test('204 returns null', () async {
      final api = createClient(
        MockClient((request) async {
          return http.Response('', 204);
        }),
      );

      final result = await api.delete('/albums/2');

      expect(result, isNull);
    });
    test('401 clears token and triggers unauthorized callback', () async {
      FlutterSecureStorage.setMockInitialValues({});

      final storage = SecureStore();

      await storage.saveToken('test-token');

      var unauthorizedCalled = false;

      final api = ApiClient(
        MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer test-token');

          return http.Response('Unauthorized', 401);
        }),
        host: 'example.com',
        secureStore: storage,
        onUnauthorized: () async {
          unauthorizedCalled = true;
        },
      );

      addTearDown(api.close);

      await expectLater(
        api.get('/albums'),
        throwsA(isA<UnauthorizedException>()),
      );

      expect(await storage.readToken(), isNull);
      expect(unauthorizedCalled, isTrue);
    });
  });
}
