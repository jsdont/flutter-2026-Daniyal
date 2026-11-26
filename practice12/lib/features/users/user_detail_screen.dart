import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Uri? _websiteUri(String value) {
    final text = value.trim();
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    return uri;
  }

  Future<void> _open(BuildContext context, Uri? uri) async {
    try {
      final opened =
          uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (opened || !context.mounted) return;
    } on Exception {
      if (!context.mounted) return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('No app can open this')));
  }

  Future<void> _copyToken(BuildContext context) async {
    try {
      final token = await context.read<SecureStore>().readToken();
      if (!context.mounted || token == null) return;
      await Clipboard.setData(ClipboardData(text: token));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Token copied')));
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not copy the token')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        children: [
          ListTile(title: const Text('ID'), subtitle: Text('${user.id}')),
          ListTile(
            title: const Text('Username'),
            subtitle: Text(user.username),
          ),
          ListTile(
            title: const Text('Email'),
            subtitle: Text(user.email),
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          ListTile(
            title: const Text('Phone'),
            subtitle: Text(user.phone.isEmpty ? '—' : user.phone),
            onTap: user.phoneDigits.isEmpty
                ? null
                : () => _open(
                    context,
                    Uri(scheme: 'tel', path: user.phoneDigits),
                  ),
          ),
          ListTile(
            title: const Text('Website'),
            subtitle: Text(user.website ?? '—'),
            onTap: switch (user.website) {
              final website? when website.isNotEmpty => () => _open(
                context,
                _websiteUri(website),
              ),
              _ => null,
            },
          ),
          ListTile(
            title: const Text('Address'),
            subtitle: Text(
              '${user.address.street}, ${user.address.suite}\n'
              '${user.address.city} ${user.address.zipcode}',
            ),
            isThreeLine: true,
          ),
          ListTile(
            title: const Text('Coordinates'),
            subtitle: Text('${user.address.geo.lat}, ${user.address.geo.lng}'),
          ),
          ListTile(
            title: const Text('Company'),
            subtitle: Text(user.company.name),
          ),
          ListTile(
            title: const Text('Catch phrase'),
            subtitle: Text(user.company.catchPhrase),
          ),
          ListTile(
            title: const Text('Business'),
            subtitle: Text(user.company.bs),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy token to clipboard'),
              onTap: () => _copyToken(context),
            ),
        ],
      ),
    );
  }
}
