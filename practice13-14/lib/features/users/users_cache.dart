import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  const UsersCache({this.host = 'jsonplaceholder.typicode.com'});
  final String host;
  String get _filename => 'users-${Uri.encodeComponent(host)}.json';

  Future<void> save(List<User> users) async {
    final directory = await getApplicationDocumentsDirectory();
    final temporary = await directory.createTemp('users-cache-');
    try {
      final file = File('${temporary.path}/users.json');
      await file.writeAsString(
        jsonEncode([for (final user in users) user.toJson()]),
        flush: true,
      );
      await file.rename('${directory.path}/$_filename');
    } finally {
      await temporary.delete(recursive: true);
    }
  }

  Future<List<User>?> load() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_filename');
      if (!await file.exists()) return null;
      final data = jsonDecode(await file.readAsString()) as List<dynamic>;
      return data
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Exception {
      if (kDebugMode) debugPrint('Saved users could not be read.');
      return null;
    } on TypeError {
      if (kDebugMode) debugPrint('Saved users have an invalid format.');
      return null;
    }
  }
}
