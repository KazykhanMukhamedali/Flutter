import 'package:flutter_test/flutter_test.dart';
import 'package:practice_14/core/api/api_exception.dart';
import 'package:practice_14/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  test('load items', () async {
    final model = UsersModel(FakeUserRepository());
    addTearDown(model.dispose);
    await model.load();
    expect(model.items.length, 2);
    expect(model.loading, false);
    expect(model.error, isNull);
  });
  test('NoConnection sets error', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, false);
  });
}
