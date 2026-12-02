import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class UsersErrorView extends StatelessWidget {
  const UsersErrorView({super.key, required this.error, required this.retry});
  final ApiException error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            error is NoConnectionException
                ? Icons.wifi_off
                : Icons.error_outline,
            size: 80,
          ),
          const SizedBox(height: 20),
          Text(
            error is NoConnectionException
                ? 'No connection'
                : 'Something Went Wrong',
          ),
          const SizedBox(height: 10),
          Text(error.toString()),
          FilledButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}
