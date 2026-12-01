import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.info, required this.host});
  final PackageInfo info;
  final String host;

  @override
  Widget build(BuildContext context) {
    const mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          ListTile(
            title: Text(info.appName),
            subtitle: Text('Version ${info.version} (${info.buildNumber})'),
          ),
          const ListTile(
            title: Text('Build'),
            subtitle: Text('$mode · ${Env.name}'),
          ),
          const ListTile(
            title: Text('Build-time API host'),
            subtitle: Text(Env.host),
          ),
          if (host != Env.host)
            ListTile(
              title: const Text('Active API host'),
              subtitle: Text(host),
            ),
          ListTile(
            title: const Text('Licences'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: info.appName,
            ),
          ),
        ],
      ),
    );
  }
}
