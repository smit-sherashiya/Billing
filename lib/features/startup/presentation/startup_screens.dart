import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/brand_mark.dart';
import '../../../shared/presentation/centered_auth_shell.dart';

class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(),
            SizedBox(height: 28),
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            SizedBox(height: 16),
            Text('Checking local data and licence…'),
          ],
        ),
      ),
    );
  }
}

class StartupErrorScreen extends ConsumerWidget {
  const StartupErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordinator = ref.watch(appCoordinatorProvider);
    return CenteredAuthShell(
      title: 'Dreamt Billing could not start',
      subtitle:
          coordinator.statusMessage ??
          'The application could not safely open its local data.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'No automatic deletion or reset was performed. If this continues, '
              'preserve the application data folder before seeking support.',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: coordinator.busy ? null : () => coordinator.initialize(),
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
