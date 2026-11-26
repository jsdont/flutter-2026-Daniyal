import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/loading_view.dart';
import 'widgets/status_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    final visibleUsers = model.items
        .where((user) => city == null || user.address.city == city)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(
                  prefs: context.read<SharedPreferencesAsync>(),
                ),
              ),
            ),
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
      ),
      body: model.loading && !model.fromCache
          ? const LoadingView()
          : switch (model.error) {
              null => Column(
                children: [
                  if (model.fromCache)
                    MaterialBanner(
                      content: const Text('Saved data · no connection'),
                      actions: [
                        TextButton(
                          onPressed: model.loading ? null : model.load,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: model.load,
                      child: visibleUsers.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(
                                    child: Text(
                                      city == null
                                          ? 'No users yet'
                                          : 'No users in $city',
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 88),
                              itemCount: visibleUsers.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final user = visibleUsers[index];
                                return ListTile(
                                  title: Text(user.name),
                                  subtitle: Text(
                                    '${user.email}\n${user.address.city}',
                                  ),
                                  isThreeLine: true,
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          UserDetailScreen(user: user),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
              NoConnectionException() => StatusView(
                message: 'No connection. Check your internet and try again.',
                onRetry: model.load,
              ),
              NotFoundException() => const StatusView(
                message: 'Users not found.',
              ),
              UnauthorizedException() => const StatusView(
                message:
                    'Sign-in data is unavailable. Sign out and sign in again.',
              ),
              ServerException(:final status) => StatusView(
                message: 'Server error ($status). Please try again.',
                onRetry: model.load,
              ),
              BadResponseException() => const StatusView(
                message: 'Could not read the server response.',
              ),
            },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: model.loading || model.saving
            ? null
            : () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
              ),
        icon: const Icon(Icons.person_add),
        label: const Text('New user'),
      ),
    );
  }
}
