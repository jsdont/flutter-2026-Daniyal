import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings_model.dart';

class DeveloperHostTile extends StatelessWidget {
  const DeveloperHostTile({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<SettingsModel>();
    return ListTile(
      title: const Text('Developer: API host'),
      subtitle: Text(model.host),
      enabled: !model.saving,
      onTap: () async {
        final key = GlobalKey<FormState>();
        var value = model.host;
        final host = await showDialog<String>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('HTTPS host'),
            content: Form(
              key: key,
              child: TextFormField(
                initialValue: value,
                onChanged: (text) => value = text.trim().toLowerCase(),
                validator: (_) =>
                    RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)*(:[0-9]{1,5})?$')
                        .hasMatch(value)
                    ? null
                    : 'Enter a host, without a scheme or path',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (key.currentState!.validate()) {
                    Navigator.pop(dialog, value);
                  }
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        );
        if (host == null || !context.mounted) return;
        try {
          await model.setHost(host);
        } on Exception {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not save the host')),
            );
          }
        }
      },
    );
  }
}
