import 'package:flutter/material.dart';

class EmptyUsers extends StatelessWidget {
  const EmptyUsers({super.key, this.city});
  final String? city;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Center(
      child: Text(city == null ? 'No users yet' : 'No users in $city'),
    ),
  );
}
