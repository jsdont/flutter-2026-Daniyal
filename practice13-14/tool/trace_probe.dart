import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';

class BrokenWire extends FakeUserRepository {
  @override
  Future<UsersResult> getAll() async {
    await Future<void>.value();
    final json = FakeUserRepository.demoUser(1, 'Leanne Graham').toJson();
    json['address']['geo']['lat'] = -37.3159;
    return (items: <User>[User.fromJson(json)], fromCache: false);
  }
}

void main() => test('read the unmapped latitude trace', () async {
  try {
    await UsersModel(BrokenWire()).load();
    fail('Expected the bad latitude to throw');
  } on TypeError catch (error, trace) {
    debugPrint('TRACE-BEGIN\n$error\n$trace\nTRACE-END');
  }
});
