import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../profile/profile_screen.dart';
import '../../settings/settings_screen.dart';

class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
  const UsersHeader({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('Users'),
    actions: [
      IconButton(
        tooltip: 'Profile',
        icon: const Icon(Icons.person),
        onPressed: () {
          final prefs = context.read<SharedPreferencesAsync>();
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ProfileScreen(prefs: prefs),
            ),
          );
        },
      ),
      IconButton(
        tooltip: 'Settings',
        icon: const Icon(Icons.settings),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
        ),
      ),
    ],
  );
}
