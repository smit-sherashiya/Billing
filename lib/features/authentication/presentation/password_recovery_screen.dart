import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/centered_auth_shell.dart';
import '../domain/password_policy.dart';
import '../domain/password_recovery_models.dart';

enum _RecoveryStep { verify, support, password, result }

class PasswordRecoveryScreen extends ConsumerStatefulWidget {
  const PasswordRecoveryScreen({super.key, this.initialUsername = ''});

  final String initialUsername;

  @override
  ConsumerState<PasswordRecoveryScreen> createState() =>
      _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState
    extends ConsumerState<PasswordRecoveryScreen> {
  final _requestFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  _RecoveryStep _step = _RecoveryStep.verify;
  PasswordRecoveryChallenge? _challenge;
  String? _message;
  bool _busy = false;
  bool _showPassword = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _clearSensitiveControllers();
    _usernameController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _createRequest() async {
    if (_busy || !_requestFormKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final challenge = await ref
          .read(passwordRecoveryServiceProvider)
          .createRequest(username: _usernameController.text);
      if (!mounted) return;
      setState(() {
        _challenge = challenge;
        _step = _RecoveryStep.support;
      });
    } on PasswordRecoveryException catch (error) {
      if (mounted) setState(() => _message = _messageFor(error.failure));
    } on Object {
      if (mounted) setState(() => _message = 'Verification failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePassword() async {
    if (_busy || !_passwordFormKey.currentState!.validate()) return;
    final challenge = _challenge;
    if (challenge == null) {
      setState(() {
        _message = 'A new recovery request is required';
        _step = _RecoveryStep.verify;
      });
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await ref
          .read(passwordRecoveryServiceProvider)
          .redeemAndReset(
            challenge: challenge,
            authorizationCode: _codeController.text,
            newPassword: _newPasswordController.text,
            confirmedPassword: _confirmPasswordController.text,
          );
      if (!mounted) return;
      _clearSensitiveControllers();
      setState(() {
        _step = _RecoveryStep.result;
        _message = null;
      });
    } on FormatException catch (error) {
      if (mounted) setState(() => _message = error.message.toString());
    } on PasswordRecoveryException catch (error) {
      if (mounted) setState(() => _message = _messageFor(error.failure));
    } on Object {
      if (mounted) {
        setState(() => _message = 'A new recovery request is required');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startNewRequest() async {
    _clearSensitiveControllers();
    final challenge = _challenge;
    if (challenge != null) {
      try {
        await ref
            .read(passwordRecoveryServiceProvider)
            .discardLocalChallenge(challenge);
      } on Object {
        // The metadata is non-secret and a subsequent request replaces it.
      }
    }
    if (!mounted) return;
    setState(() {
      _challenge = null;
      _message = null;
      _step = _RecoveryStep.verify;
    });
  }

  Future<void> _cancel() async {
    _clearSensitiveControllers();
    final challenge = _challenge;
    if (challenge != null) {
      try {
        await ref
            .read(passwordRecoveryServiceProvider)
            .discardLocalChallenge(challenge);
      } on Object {
        // Cancellation never changes credentials, even if cleanup is delayed.
      }
    }
    if (!mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    Navigator.of(context).pop(false);
  }

  Future<void> _returnToLogin() async {
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  void _clearSensitiveControllers() {
    _codeController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _clearSensitiveControllers();
        } else {
          unawaited(_cancel());
        }
      },
      child: CenteredAuthShell(
        width: 520,
        title: _title,
        subtitle: _subtitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StepIndicator(current: _step.index),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: switch (_step) {
                _RecoveryStep.verify => _buildVerifyStep(),
                _RecoveryStep.support => _buildSupportStep(),
                _RecoveryStep.password => _buildPasswordStep(),
                _RecoveryStep.result => _buildResultStep(),
              },
            ),
            if (_message != null) ...[
              const SizedBox(height: 16),
              _RecoveryNotice(message: _message!),
            ],
            if (_step != _RecoveryStep.result) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: _busy ? null : _cancel,
                child: const Text('Cancel'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVerifyStep() => Form(
    key: _requestFormKey,
    child: Column(
      key: const ValueKey('recovery-verify-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const Key('recovery-username-field'),
          controller: _usernameController,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _createRequest(),
          decoration: const InputDecoration(
            labelText: 'Username',
            prefixIcon: Icon(Icons.person_outline),
          ),
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Username is required.'
              : null,
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('create-recovery-request'),
          onPressed: _busy ? null : _createRequest,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create recovery request'),
        ),
      ],
    ),
  );

  Widget _buildSupportStep() {
    final challenge = _challenge!;
    return Column(
      key: const ValueKey('recovery-support-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Contact SpeedyBill support and provide this recovery reference. '
          'After your account is verified, support will give you a one-time '
          'recovery code.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recovery reference',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              SelectableText(
                challenge.supportReference,
                key: const Key('recovery-support-reference'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Request expires ${DateFormat('dd MMM yyyy, h:mm a').format(challenge.requestExpiresAt.toLocal())}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('continue-to-recovery-code'),
          onPressed: _busy
              ? null
              : () {
                  if (!DateTime.now().toUtc().isBefore(
                    challenge.requestExpiresAt,
                  )) {
                    setState(() => _message = 'Recovery request expired');
                    return;
                  }
                  setState(() {
                    _message = null;
                    _step = _RecoveryStep.password;
                  });
                },
          child: const Text('I have a recovery code'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: _busy ? null : _startNewRequest,
          child: const Text('Create new recovery request'),
        ),
      ],
    );
  }

  Widget _buildPasswordStep() => Form(
    key: _passwordFormKey,
    child: Column(
      key: const ValueKey('recovery-password-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const Key('recovery-code-field'),
          controller: _codeController,
          autofocus: true,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(
            labelText: 'Recovery code',
            prefixIcon: Icon(Icons.verified_user_outlined),
          ),
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Recovery code is required.'
              : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('recovery-new-password-field'),
          controller: _newPasswordController,
          obscureText: !_showPassword,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: 'New password',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: _showPassword ? 'Hide passwords' : 'Show passwords',
              onPressed: () => setState(() => _showPassword = !_showPassword),
              icon: Icon(
                _showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'New password is required.';
            }
            if (!PasswordPolicy.meetsMinimumLength(value)) {
              return PasswordPolicy.minimumLengthMessage;
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('recovery-confirm-password-field'),
          controller: _confirmPasswordController,
          obscureText: !_showPassword,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _changePassword(),
          autofillHints: const [AutofillHints.newPassword],
          decoration: const InputDecoration(
            labelText: 'Confirm new password',
            prefixIcon: Icon(Icons.lock_reset_outlined),
          ),
          validator: (value) => value != _newPasswordController.text
              ? 'Passwords do not match.'
              : null,
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('change-recovered-password'),
          onPressed: _busy ? null : _changePassword,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Change password'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : _startNewRequest,
          child: const Text('Create new recovery request'),
        ),
      ],
    ),
  );

  Widget _buildResultStep() => Column(
    key: const ValueKey('recovery-result-step'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Icon(
        Icons.check_circle_outline,
        size: 40,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(height: 12),
      Text(
        'Password changed successfully',
        key: const Key('recovery-success-message'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      Text(
        'Return to Login and sign in with your new password.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('return-to-login'),
        onPressed: _returnToLogin,
        child: const Text('Return to Login'),
      ),
    ],
  );

  String get _title => switch (_step) {
    _RecoveryStep.verify => 'Verify this installation',
    _RecoveryStep.support => 'Contact SpeedyBill support',
    _RecoveryStep.password => 'Create new password',
    _RecoveryStep.result => 'Recovery complete',
  };

  String get _subtitle => switch (_step) {
    _RecoveryStep.verify =>
      'Password recovery requires an internet connection and support authorization.',
    _RecoveryStep.support =>
      'The reference identifies this request; it does not prove ownership by itself.',
    _RecoveryStep.password =>
      'Enter the short-lived code issued after support verifies your account.',
    _RecoveryStep.result =>
      'Your local business data and licence are unchanged.',
  };

  static String _messageFor(PasswordRecoveryFailure failure) =>
      switch (failure) {
        PasswordRecoveryFailure.internetRequired =>
          'Internet connection required for password recovery',
        PasswordRecoveryFailure.verificationFailed => 'Verification failed',
        PasswordRecoveryFailure.requestExpired => 'Recovery request expired',
        PasswordRecoveryFailure.newRequestRequired =>
          'A new recovery request is required',
      };
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    const labels = ['Verify', 'Support', 'Password', 'Result'];
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var index = 0; index < labels.length; index++) ...[
          Expanded(
            child: Column(
              children: [
                Icon(
                  index < current
                      ? Icons.check_circle
                      : index == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: index <= current
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  labels[index],
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _RecoveryNotice extends StatelessWidget {
  const _RecoveryNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: TextStyle(color: scheme.onErrorContainer)),
    );
  }
}
