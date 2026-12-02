import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.retry});
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => MaterialBanner(
    content: const Text('Saved data · no connection'),
    leading: const Icon(Icons.wifi_off),
    actions: [TextButton(onPressed: retry, child: const Text('Retry'))],
  );
}
