import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/centered_auth_shell.dart';
import '../data/fake_license_service.dart';
import '../domain/license_models.dart';

class LicenseActivationScreen extends ConsumerStatefulWidget {
  const LicenseActivationScreen({super.key});

  @override
  ConsumerState<LicenseActivationScreen> createState() =>
      _LicenseActivationScreenState();
}

class _LicenseActivationScreenState
    extends ConsumerState<LicenseActivationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _licenseController = TextEditingController();
  final _mobileController = TextEditingController();

  @override
  void dispose() {
    _licenseController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await ref
        .read(appCoordinatorProvider)
        .activate(
          licenseIdentifier: _licenseController.text,
          mobileNumber: _mobileController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = ref.watch(appCoordinatorProvider);
    return CenteredAuthShell(
      title: 'Activate this computer',
      subtitle:
          'A lifetime licence is registered once to this Windows computer. '
          'Your business and billing data stays on this device.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _licenseController,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Licence identifier',
                prefixIcon: Icon(Icons.key_outlined),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Licence identifier is required.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Registered mobile number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) =>
                  RegExp(r'^[6-9][0-9]{9}$').hasMatch(value?.trim() ?? '')
                  ? null
                  : 'Enter a valid 10-digit Indian mobile number.',
            ),
            if (coordinator.statusMessage != null) ...[
              const SizedBox(height: 16),
              _StatusNotice(
                message: coordinator.statusMessage!,
                isError: coordinator.licenseStatus != LicenseStatus.active,
              ),
            ],
            if (kDebugMode) ...[
              const SizedBox(height: 16),
              Text(
                'Debug licence: '
                '${FakeLicenseService.developmentLicenseIdentifier}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: coordinator.busy ? null : _submit,
              child: coordinator.busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Activate Lifetime Licence'),
            ),
            const SizedBox(height: 12),
            Text(
              'Activation sends only the licence identifier, registered mobile '
              'number, and device identifier to the future licence service.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class LicenseRestrictedScreen extends ConsumerWidget {
  const LicenseRestrictedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordinator = ref.watch(appCoordinatorProvider);
    return CenteredAuthShell(
      title: _titleFor(coordinator.licenseStatus),
      subtitle:
          coordinator.statusMessage ?? _messageFor(coordinator.licenseStatus),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your local database and files have not been deleted or '
                    'modified. Read-only billing access will be added in a '
                    'later approved phase.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: coordinator.busy ? null : () => coordinator.initialize(),
            icon: const Icon(Icons.refresh),
            label: const Text('Check Licence Again'),
          ),
          const SizedBox(height: 12),
          Text(
            coordinator.errorCode == null
                ? 'Contact your licence administrator if the issue continues.'
                : 'Reference: ${coordinator.errorCode}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _titleFor(LicenseStatus status) {
    return switch (status) {
      LicenseStatus.revoked => 'Licence revoked',
      LicenseStatus.deviceMismatch => 'Different computer detected',
      LicenseStatus.networkUnavailable => 'Licence server unavailable',
      LicenseStatus.invalid => 'Licence invalid',
      LicenseStatus.serverError => 'Licence configuration issue',
      _ => 'Licence access restricted',
    };
  }

  String _messageFor(LicenseStatus status) {
    return switch (status) {
      LicenseStatus.revoked =>
        'The licence server has marked this lifetime licence as revoked.',
      LicenseStatus.deviceMismatch =>
        'This lifetime licence is registered to a different computer.',
      LicenseStatus.networkUnavailable =>
        'The licence server could not be reached. Try again when online.',
      LicenseStatus.invalid => 'The stored licence could not be validated.',
      LicenseStatus.serverError =>
        'The licence service is unavailable or not configured.',
      _ => 'Licence validation is required before sign-in.',
    };
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message),
    );
  }
}
