import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  // Snapshot of GET /users/1, independent of our encoder and fake.
  final json = jsonDecode('''{
    "id":1, "name":"Leanne Graham", "username":"Bret", "email":"Sincere@april.biz",
    "address":{"street":"Kulas Light","suite":"Apt. 556","city":"Gwenborough",
      "zipcode":"92998-3874","geo":{"lat":"-37.3159","lng":"81.1496"}},
    "phone":"1-770-736-8031 x56442","website":"hildegard.org",
    "company":{"name":"Romaguera-Crona","catchPhrase":"Multi-layered client-server neural-net","bs":"harness real-time e-markets"}
  }''') as Map<String, dynamic>;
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
