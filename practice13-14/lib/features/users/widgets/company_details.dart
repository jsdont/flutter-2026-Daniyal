import 'package:flutter/material.dart';

import '../user.dart';

class CompanyDetails extends StatelessWidget {
  const CompanyDetails({super.key, required this.user});
  final User user;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(title: const Text('Company'), subtitle: Text(user.company.name)),
      ListTile(
        title: const Text('Catch phrase'),
        subtitle: Text(user.company.catchPhrase),
      ),
      ListTile(title: const Text('Business'), subtitle: Text(user.company.bs)),
    ],
  );
}
