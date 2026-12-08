import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this.secureStore,
    this.requiresAuth = true,
    this.userAgent,
    this.onUnauthorized,
  });

  final http.Client _client;
  final SecureStore secureStore;

  final String host;
  final bool requiresAuth;
  final String? userAgent;
  final Future<void> Function()? onUnauthorized;

  static const _timeout = Duration(seconds: 10);

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) {
    return _send('POST', path, body: body);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) {
    return _send('PUT', path, body: body);
  }

  Future<dynamic> delete(String path) {
    return _send('DELETE', path);
  }

  Future<Map<String, String>> _headers() async {
    final headers = <String, String>{'Accept': 'application/json'};

    if (userAgent != null && !kIsWeb) {
      headers['User-Agent'] = userAgent ?? '';
    }

    if (requiresAuth) {
      final token = await secureStore.readToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final stopwatch = Stopwatch()..start();
    final uri = Uri.https(host, path, query);

    int? statusCode;

    try {
      final headers = await _headers();

      final request = http.Request(method, uri);
      request.headers.addAll(headers);

      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }

      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);

      statusCode = response.statusCode;

      if (statusCode == 401 && requiresAuth) {
        await secureStore.deleteToken();
        await onUnauthorized?.call();
      }

      _check(response);

      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('Request timed out. Please try again.');
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      stopwatch.stop();

      if (kDebugMode) {
        log(
          '$method $path → ${statusCode ?? "failed"} '
          '(${stopwatch.elapsedMilliseconds} ms)',
          name: 'api',
        );
      }
    }
  }

  void _check(http.Response response) {
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      return;
    }

    if (status == 401) {
      throw const UnauthorizedException();
    }

    if (status == 404) {
      throw const NotFoundException();
    }

    if (status >= 500) {
      throw ServerException(status);
    }

    if (status >= 400) {
      throw ClientException(status);
    }

    throw BadResponseException('Unexpected HTTP status: $status');
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode == 204 || response.bodyBytes.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('Server returned invalid JSON.');
    }
  }

  void close() {
    _client.close();
  }
}
