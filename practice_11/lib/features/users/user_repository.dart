import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  final ApiClient _apiClient;

  const UserRepository(this._apiClient);

  factory UserRepository.standard() {
    return UserRepository(ApiClient(http.Client()));
  }

  Future<List<User>> getAll() async {
    final data = await _apiClient.get('/users');

    try {
      final list = data as List<dynamic>;

      return list
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException(e.toString());
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  Future<User> getById(int id) async {
    final data = await _apiClient.get('/users/$id');

    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException(e.toString());
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  Future<User> create(User draft) async {
    final body = draft.toJson();
    body.remove('id');

    final data = await _apiClient.post('/users', body);

    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException(e.toString());
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  void close() {
    _apiClient.close();
  }
}
