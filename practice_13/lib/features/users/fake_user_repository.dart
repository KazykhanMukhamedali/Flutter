import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});
  final bool fail;
  final Duration delay;
  static User sample(int id) => User(
    id: id,
    name: 'Demo $id',
    username: 'demo$id',
    email: 'demo$id@example.com',
    phone: '',
    address: const Address(
      street: '',
      suite: '',
      city: 'Almaty',
      zipcode: '',
      geo: Geo(lat: 0, lng: 0),
    ),
    company: (name: '', catchPhrase: ''),
    companyBs: '',
  );
  Future<void> _check() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _check();
    return (items: [sample(1), sample(2)], fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _check();
    return sample(id);
  }

  @override
  Future<User> create(User draft) async {
    await _check();
    return draft;
  }

  @override
  void close() {}
}
