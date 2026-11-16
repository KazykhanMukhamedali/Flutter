import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  final http.Client _client;

  static const String _host = 'jsonplaceholder.typicode.com';

  static const Duration _timeout = Duration(seconds: 10);

  const ApiClient(this._client);

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.https(_host, path, queryParameters);

    final response = await _send(
      'GET',
      uri,
      () => _client.get(uri, headers: {'Accept': 'application/json'}),
    );

    _check(response);

    return _decode(response);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.https(_host, path);

    final response = await _send(
      'POST',
      uri,
      () => _client.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      ),
    );

    _check(response);

    if (response.statusCode != 201) {
      throw BadResponseException(
        'Expected 201, received ${response.statusCode}',
      );
    }

    return _decode(response);
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Future<http.Response> Function() request,
  ) async {
    final stopwatch = Stopwatch()..start();

    developer.log('$method $uri', name: 'ApiClient');

    try {
      final response = await request().timeout(_timeout);

      developer.log(
        '$method $uri -> ${response.statusCode} '
        '(${stopwatch.elapsedMilliseconds} ms)',
        name: 'ApiClient',
      );

      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      stopwatch.stop();
    }
  }

  void _check(http.Response response) {
    final status = response.statusCode;

    if (status == 401) {
      throw const UnauthorizedException();
    }

    if (status == 404) {
      throw const NotFoundException();
    }

    if (status >= 500 && status <= 599) {
      throw ServerException(status);
    }

    if (status < 200 || status >= 300) {
      throw BadResponseException('Unexpected HTTP status: $status');
    }
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  void close() {
    _client.close();
  }
}
