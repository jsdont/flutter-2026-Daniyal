import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? token})
    : _signedIn = token?.isNotEmpty ?? false;

  final SecureStore _store;
  bool _signedIn;
  bool busy = false;
  bool _disposed = false;

  bool get signedIn => _signedIn;

  Future<void> login(String email, String password) async {
    if (busy || _disposed) return;
    if (password.length < 8) {
      throw ArgumentError('Use at least 8 characters.');
    }
    busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (_disposed) return;
      final token = 'tok_${email.trim().hashCode}';
      await _store.saveToken(token);
      if (_disposed) return;
      _signedIn = true;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> logout() async {
    if (busy || _disposed) return;
    busy = true;
    notifyListeners();
    try {
      await _store.clear();
      if (_disposed) return;
      _signedIn = false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
