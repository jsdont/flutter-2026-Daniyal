import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class StatusView extends StatelessWidget {
  const StatusView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(switch (error) {
              NoConnectionException() => 'No connection',
              ServerException(:final status) => 'Server error ($status)',
              NotFoundException() => 'Users not found',
              UnauthorizedException() => 'Please sign in again',
              BadResponseException() => 'Could not read the server response',
            }, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
