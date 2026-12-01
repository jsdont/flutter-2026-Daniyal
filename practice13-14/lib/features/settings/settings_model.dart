import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    required this.dark,
    this.city,
    required this.host,
  });

  final SharedPreferencesAsync _prefs;
  bool dark;
  String? city;
  String host;
  Future<void> setHost(String value) async {
    if (!kDebugMode || saving || _disposed) return;
    saving = true;
    notifyListeners();
    try {
      await _prefs.setString('apiHost', value);
      host = value;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  bool saving = false;
  bool _disposed = false;

  Future<void> setDark(bool value) async {
    if (saving || _disposed) return;
    final previous = dark;
    dark = value;
    saving = true;
    notifyListeners();
    try {
      await _prefs.setBool('darkMode', value);
    } catch (_) {
      dark = previous;
      rethrow;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> setCity(String? value) async {
    if (saving || _disposed) return;
    final previous = city;
    city = value;
    saving = true;
    notifyListeners();
    try {
      if (value == null) {
        await _prefs.remove('cityFilter');
      } else {
        await _prefs.setString('cityFilter', value);
      }
    } catch (_) {
      city = previous;
      rethrow;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
