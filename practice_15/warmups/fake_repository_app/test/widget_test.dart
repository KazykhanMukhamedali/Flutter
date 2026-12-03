import 'package:flutter_test/flutter_test.dart';
import 'package:fake_repository_app/main.dart';

void main() {
  test('all repository states', () async {
    final r = FakeRepository();
    final m = UsersModel(r);
    await m.load();
    expect(m.status, Status.data);
    r.fail = true;
    await m.load();
    expect(m.status, Status.error);
    r.fail = false;
    r.empty = true;
    await m.load();
    expect(m.status, Status.empty);
    m.dispose();
  });
}
