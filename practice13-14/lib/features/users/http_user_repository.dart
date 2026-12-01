import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

class HttpUserRepository implements UserRepository {
  HttpUserRepository.withCache(this._api, this._cache);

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
          .map((item) => _parseUser(item, 'users'))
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
      if (data case {'address': {'geo': {'lat': final lat}}}
          when lat is! String) {
        throw const BadResponseException('users: lat is not a String');
      }
      throw BadResponseException('$path: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$path: $error');
    }
  }

  void dispose() {
    _api.close();
  }
}
