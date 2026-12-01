import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  final json = FakeUserRepository.demoUser(1, 'Leanne Graham').toJson();
  test('reads the name, nested city and decimal latitude', () {
    final user = User.fromJson(json);
    expect(
      (user.name, user.address.city, user.address.geo.lat),
      ('Leanne Graham', 'Gwenborough', -37.3159),
    );
  });
  test('rejects an id encoded as a string', () {
    expect(
      () => User.fromJson({...json, 'id': '1'}),
      throwsA(isA<TypeError>()),
    );
  });
  test('the wire contract requires a string latitude', () {
    expect(
      () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
      throwsA(isA<TypeError>()),
    );
  });
}
