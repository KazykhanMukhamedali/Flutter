import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
  void close();
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, {this.cache});
  final ApiClient _api;
  final UsersCache? cache;
  User _parse(dynamic data) {
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e, stack) {
      log('Invalid user data', name: 'users', error: e, stackTrace: stack);
      final geo = data is Map && data['address'] is Map
          ? data['address']['geo']
          : null;
      throw BadResponseException(
        geo is Map && geo['lat'] is! String
            ? 'users: lat is not a String'
            : 'Invalid user data',
      );
    } on FormatException {
      throw const BadResponseException('Invalid user data');
    }
  }

  @override
  Future<UsersResult> getAll() async {
    try {
      final data = await _api.get('/users') as List;
      final users = data.map(_parse).toList();
      await cache?.save(users);
      return (items: users, fromCache: false);
    } on NoConnectionException {
      final saved = await cache?.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    } on TypeError {
      throw const BadResponseException('Invalid user list');
    }
  }

  @override
  Future<User> getById(int id) async => _parse(await _api.get('/users/$id'));
  @override
  Future<User> create(User draft) async =>
      _parse(await _api.post('/users', draft.toJson()..remove('id')));
  @override
  void close() => _api.close();
}
