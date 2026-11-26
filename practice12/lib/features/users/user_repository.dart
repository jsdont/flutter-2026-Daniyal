import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'user.dart';
import 'users_cache.dart';

class UserRepository {
  UserRepository(this._api, this._cache);

  factory UserRepository.network(SecureStore store) {
    return UserRepository(ApiClient(http.Client(), store), const UsersCache());
  }

  final ApiClient _api;
  final UsersCache _cache;

  Future<({List<User> items, bool fromCache})> getAll() async {
    try {
      final fresh = await _fetch();
      try {
        await _cache.save(fresh);
      } on Exception {
        debugPrint('Users loaded, but their cache could not be saved.');
      }
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final data = await _api.get('/users');
    try {
      return (data as List<dynamic>)
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (error) {
      throw BadResponseException('users: $error');
    } on FormatException catch (error) {
      throw BadResponseException('users: $error');
    }
  }

  Future<User> getById(int id) async {
    final path = '/users/$id';
    final data = await _api.get(path);
    return _parseUser(data, path);
  }

  Future<User> create(User draft) async {
    final data = await _api.post('/users', draft.toJson());
    return _parseUser(data, '/users');
  }

  User _parseUser(dynamic data, String path) {
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('$path: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$path: $error');
    }
  }

  void dispose() {
    _api.close();
  }
}
