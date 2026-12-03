import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/users_model.dart';

void main() {
  test('load publishes two users and clears loading', () async {
    final model = UsersModel(FakeUserRepository());
    await model.load();
    expect((model.items.length, model.loading, model.error), (2, false, null));
  });
  test('load preserves NoConnection for the screen', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
