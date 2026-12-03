import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/city_filter.dart';
import 'widgets/empty_users.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/status_view.dart';
import 'widgets/user_tile.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel?>()?.city;
    final users = model.items
        .where((u) => city == null || u.address.city == city)
        .toList();
    return Scaffold(
      appBar: const UsersHeader(),
      body: switch ((model.loading && !model.fromCache, model.error)) {
        (true, _) => const LoadingView(),
        (_, final error?) => StatusView(error: error, onRetry: model.load),
        _ => Column(
          children: [
            if (model.fromCache)
              OfflineBanner(busy: model.loading, retry: model.load),
            CityFilter(
              cities: {for (final u in model.items) u.address.city, ?city},
              selected: city,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: model.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 88),
                  children: [
                    if (users.isEmpty) EmptyUsers(city: city),
                    for (final user in users) UserTile(user: user),
                  ],
                ),
              ),
            ),
          ],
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
