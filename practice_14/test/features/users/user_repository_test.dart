import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:practice_14/core/api/api_client.dart';
import 'package:practice_14/core/api/api_exception.dart';
import 'package:practice_14/features/users/user_repository.dart';

import 'user_test.dart' show userJson;

void main() {
  for (final status in [404, 500]) {
    test('HTTP $status mapping', () async {
      final repo = HttpUserRepository(
        ApiClient(
          MockClient((_) async => http.Response('{"error":"gone"}', status)),
          () async => null,
        ),
      );
      addTearDown(repo.close);
      await expectLater(
        repo.getById(99),
        throwsA(
          status == 404 ? isA<NotFoundException>() : isA<ServerException>(),
        ),
      );
    });
  }
  test('socket mapping', () async {
    final repo = HttpUserRepository(
      ApiClient(
        MockClient((_) async => throw const SocketException('down')),
        () async => null,
      ),
    );
    addTearDown(repo.close);
    await expectLater(repo.getById(99), throwsA(isA<NoConnectionException>()));
  });
  test('numeric latitude maps to BadResponse', () async {
    final data = jsonDecode(userJson) as Map<String, dynamic>;
    data['address']['geo']['lat'] = -37.3159;
    final repo = HttpUserRepository(
      ApiClient(
        MockClient((_) async => http.Response(jsonEncode([data]), 200)),
        () async => null,
      ),
    );
    addTearDown(repo.close);
    await expectLater(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          'users: lat is not a String',
        ),
      ),
    );
  });
}
