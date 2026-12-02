import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client,
    this._readToken, {
    this.host = 'jsonplaceholder.typicode.com',
  });
  final String host;

  static ApiClient standard(
    Future<String?> Function() readToken, {
    required String host,
  }) => ApiClient(http.Client(), readToken, host: host);

  final http.Client _client;
  final Future<String?> Function() _readToken;

  Future<Map<String, String>> _headers() async {
    final token = await _readToken();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && host == 'jsonplaceholder.typicode.com')
        'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String path) async {
    return _send(
      () async => _client.get(Uri.https(host, path), headers: await _headers()),
    );
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    return _send(
      () async => _client.post(
        Uri.https(host, path),
        headers: await _headers(),
        body: jsonEncode(body),
      ),
    );
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 10));

      final status = response.statusCode;

      if (status == 401) {
        throw const UnauthorizedException();
      }
      if (status == 404) {
        throw const NotFoundException();
      }
      if (status >= 500) {
        throw ServerException(status);
      }
      if (status < 200 || status >= 300) {
        throw BadResponseException('HTTP $status');
      }

      return jsonDecode(response.body);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } on FormatException {
      throw const BadResponseException('Invalid JSON');
    }
  }

  void close() => _client.close();
}
