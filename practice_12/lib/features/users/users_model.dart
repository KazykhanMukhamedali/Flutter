import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  final UserRepository _repository;

  UsersModel(this._repository);

  bool _loading = false;
  bool _fromCache = false;
  bool _saving = false;
  bool _disposed = false;

  ApiException? _error;
  List<User> _items = [];

  bool get loading => _loading;
  bool get fromCache => _fromCache;
  bool get saving => _saving;
  ApiException? get error => _error;
  List<User> get items => List.unmodifiable(_items);

  Future<void> load() async {
    if (_loading || _saving || _disposed) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getAll();
      _items = result.items;
      _fromCache = result.fromCache;
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _loading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  Future<void> refresh() async {
    await load();
  }

  Future<void> addUser({
    required String name,
    required String username,
    required String email,
  }) async {
    if (_saving || _loading || _disposed) return;

    _saving = true;
    notifyListeners();

    const emptyAddress = Address(
      street: '',
      suite: '',
      city: '',
      zipcode: '',
      geo: Geo(lat: 0, lng: 0),
    );

    final draft = User(
      id: 0,
      name: name,
      username: username,
      email: email,
      phone: '',
      website: null,
      address: emptyAddress,
      company: (name: '', catchPhrase: ''),
      companyBs: '',
    );

    try {
      final created = await _repository.create(draft);

      _items = [created, ..._items];
    } finally {
      _saving = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.close();
    super.dispose();
  }
}
