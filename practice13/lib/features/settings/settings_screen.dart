import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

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
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              key: ValueKey(settings.city),
              initialValue: settings.city ?? '',
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'City'),
              items: [
                const DropdownMenuItem(value: '', child: Text('All cities')),
                for (final city in cities)
                  DropdownMenuItem(value: city, child: Text(city)),
              ],
              onChanged: settings.saving
                  ? null
                  : (value) => _save(
                      context,
                      () => settings.setCity(value == '' ? null : value),
                    ),
            ),
          ),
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
