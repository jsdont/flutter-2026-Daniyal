import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import '../users/widgets/city_filter.dart';
import 'settings_model.dart';
import 'developer_host_tile.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _save(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the change. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();
    final users = context.watch<UsersModel>();
    final cities = {
      for (final user in users.items)
        if (user.address.city.isNotEmpty) user.address.city,
      ?settings.city,
    }.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: settings.saving
                ? null
                : (value) => _save(context, () => settings.setDark(value)),
          ),
          CityFilter(cities: cities.toSet(), selected: settings.city),
          ListTile(
            title: const Text('About'),
            onTap: () async {
              final info = await PackageInfo.fromPlatform();
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => AboutScreen(info: info, host: settings.host),
                ),
              );
            },
          ),
          if (kDebugMode) const DeveloperHostTile(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            enabled: !auth.busy && !settings.saving,
            onTap: () => _save(context, auth.logout),
          ),
        ],
      ),
    );
  }
}
