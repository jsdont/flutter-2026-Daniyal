import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.busy, required this.retry});
  final bool busy;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => MaterialBanner(
    content: const Text('Saved data — no connection'),
    actions: [
      TextButton(onPressed: busy ? null : retry, child: const Text('Retry')),
    ],
  );
}
