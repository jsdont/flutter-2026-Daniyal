import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) {
    return _storage.write(key: 'token', value: token);
  }

  Future<String?> readToken() {
    return _storage.read(key: 'token');
  }

  Future<void> clear() {
    return _storage.delete(key: 'token');
  }
}
