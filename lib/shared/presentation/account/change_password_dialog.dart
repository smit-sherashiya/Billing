import 'package:flutter/material.dart';

import '../../../features/authentication/domain/password_policy.dart';
import '../design_system/design_system.dart';

class PasswordChangeRequest {
  const PasswordChangeRequest({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}

Future<PasswordChangeRequest?> showChangePasswordPrompt(BuildContext context) =>
    showDialog<PasswordChangeRequest>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _ChangePasswordDialog(),
    );

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _newPasswordError;
  String? _confirmationError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Change Password'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('current-password-field'),
            controller: _current,
            obscureText: true,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Current password'),
          ),
          const SizedBox(height: SpeedySpacing.sm),
          TextField(
            key: const Key('new-password-field'),
            controller: _next,
            obscureText: true,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_newPasswordError != null) {
                setState(() => _newPasswordError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'New password',
              errorText: _newPasswordError,
            ),
          ),
          const SizedBox(height: SpeedySpacing.sm),
          TextField(
            key: const Key('confirm-password-field'),
            controller: _confirm,
            obscureText: true,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_confirmationError != null) {
                setState(() => _confirmationError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Confirm new password',
              errorText: _confirmationError,
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('confirm-password-change'),
        onPressed: _submit,
        child: const Text('Change Password'),
      ),
    ],
  );

  void _submit() {
    if (!PasswordPolicy.meetsMinimumLength(_next.text)) {
      setState(() {
        _newPasswordError = PasswordPolicy.minimumLengthMessage;
        _confirmationError = null;
      });
      return;
    }
    if (_next.text != _confirm.text) {
      setState(() {
        _newPasswordError = null;
        _confirmationError = 'New passwords do not match.';
      });
      return;
    }
    Navigator.pop(
      context,
      PasswordChangeRequest(
        currentPassword: _current.text,
        newPassword: _next.text,
      ),
    );
  }
}
