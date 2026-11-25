import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'user.dart';
import 'users_cache.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;
  final UsersCache _cache = UsersCache();

  factory UserRepository.standard() {
    return UserRepository(ApiClient(http.Client(), SecureStore()));
  }

  Future<({List<User> items, bool fromCache})> getAll() async {
    try {
      final data = await _api.get('/users') as List;

      final users = data
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();

      await _cache.save(users);

      return (items: users, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    } on TypeError {
      throw const BadResponseException('Invalid user data');
    }
  }

  Future<User> getById(int id) async {
    final data = await _api.get('/users/$id');
    return User.fromJson(data as Map<String, dynamic>);
  }

  Future<User> create(User user) async {
    final body = user.toJson()..remove('id');
    final data = await _api.post('/users', body);
    return User.fromJson(data as Map<String, dynamic>);
  }

  void close() => _api.close();
}
