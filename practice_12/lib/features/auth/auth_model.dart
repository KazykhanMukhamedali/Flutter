import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this.store, this._token);

  final SecureStore store;
  String? _token;
  bool loading = false;

  bool get isLoggedIn => _token != null;

  Future<void> login(String email, String password) async {
    if (password.length < 8 || loading) return;

    loading = true;
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      final token = 'tok_${email.hashCode}';
      await store.saveToken(token);
      _token = token;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await store.deleteToken();
    _token = null;
    notifyListeners();
  }
}
