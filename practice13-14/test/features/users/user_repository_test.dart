import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

class _NoToken extends Fake implements SecureStore {
  @override
  Future<String?> readToken() async => null;
}

void main() {
  HttpUserRepository repo(MockClientHandler reply) =>
      HttpUserRepository.withCache(
        ApiClient(MockClient(reply), _NoToken()),
        const UsersCache(),
      );
  for (final (status, match) in [
    (404, isA<NotFoundException>()),
    (500, isA<ServerException>()),
  ]) {
    test('maps HTTP $status', () async {
      final users = repo((_) async => http.Response('{}', status));
      await expectLater(users.getById(99), throwsA(match));
    });
  }
  test('maps a disconnected socket', () async {
    final users = repo((_) async => throw const SocketException('down'));
    await expectLater(users.getById(1), throwsA(isA<NoConnectionException>()));
  });
  test(
    'identifies the planted malformed latitude at the repository boundary',
    () async {
      final json = FakeUserRepository.demoUser(1, 'Leanne Graham').toJson();
      json['address']['geo']['lat'] = -37.3159;
      final users = repo((_) async => http.Response(jsonEncode([json]), 200));
      await expectLater(
        users.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            'users: lat is not a String',
          ),
        ),
      );
    },
  );
}
