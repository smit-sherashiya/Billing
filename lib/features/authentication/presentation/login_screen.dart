import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_branding.dart';
import '../../../app/providers.dart';
import '../../../shared/presentation/centered_auth_shell.dart';
import '../domain/authentication_models.dart';
import '../domain/password_policy.dart';
import 'password_recovery_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _showPassword = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final coordinator = ref.read(appCoordinatorProvider);
    if (coordinator.busy || !_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _error = null;
      _success = null;
    });

    if (!coordinator.hasProvisionedUser) {
      try {
        await coordinator.provisionInitialUser(
          username: _usernameController.text,
          password: _passwordController.text,
        );
      } on FormatException catch (error) {
        if (mounted) {
          setState(() => _error = error.message.toString());
        }
      } catch (_) {
        if (mounted) {
          setState(() => _error = 'Local sign-in could not be set up safely.');
        }
      }
      return;
    }

    final result = await coordinator.login(
      username: _usernameController.text,
      password: _passwordController.text,
    );
    if (!mounted || result.isSuccess) {
      return;
    }
    setState(() {
      _error = switch (result.status) {
        AuthenticationStatus.temporarilyLocked =>
          'Too many failed attempts. Try again in '
              '${result.retryAfter?.inSeconds ?? 30} seconds.',
        _ => 'Invalid username or password',
      };
    });
  }

  Future<void> _openPasswordRecovery() async {
    _passwordController.clear();
    final recovered = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            PasswordRecoveryScreen(initialUsername: _usernameController.text),
      ),
    );
    if (!mounted || recovered != true) return;
    setState(() {
      _error = null;
      _success = 'Password changed successfully';
    });
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = ref.watch(appCoordinatorProvider);
    final isProvisioning = !coordinator.hasProvisionedUser;
    return CenteredAuthShell(
      title: isProvisioning ? 'Set up local sign-in' : 'Welcome back',
      subtitle: isProvisioning
          ? 'Create the one client login for this activated computer. '
                'The password is stored only as a secure local hash.'
          : 'Sign in to ${AppBranding.applicationName}. Login is required every time the application starts.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (coordinator.statusMessage != null &&
                  coordinator.statusMessage!.contains('locked')) ...[
                _Notice(message: coordinator.statusMessage!),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _usernameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Username is required.';
                  }
                  if (isProvisioning &&
                      !RegExp(
                        r'^[a-zA-Z0-9._-]{3,64}$',
                      ).hasMatch(value.trim())) {
                    return 'Use 3–64 letters, numbers, dots, underscores, or hyphens.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: !_showPassword,
                textInputAction: isProvisioning
                    ? TextInputAction.next
                    : TextInputAction.done,
                onFieldSubmitted: isProvisioning ? null : (_) => _submit(),
                autofillHints: [
                  isProvisioning
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _showPassword ? 'Hide password' : 'Show password',
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required.';
                  }
                  if (isProvisioning &&
                      !PasswordPolicy.meetsMinimumLength(value)) {
                    return 'Use at least ${PasswordPolicy.minimumLength} characters.';
                  }
                  return null;
                },
              ),
              if (!isProvisioning) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: const Key('forgot-password-action'),
                    onPressed: coordinator.busy ? null : _openPasswordRecovery,
                    child: const Text('Forgot password?'),
                  ),
                ),
              ],
              if (isProvisioning) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmController,
                  obscureText: !_showPassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: Icon(Icons.lock_reset_outlined),
                  ),
                  validator: (value) => value != _passwordController.text
                      ? 'Passwords do not match.'
                      : null,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                _Notice(message: _error!, isError: true),
              ],
              if (_success != null) ...[
                const SizedBox(height: 16),
                _Notice(message: _success!),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: coordinator.busy ? null : _submit,
                child: coordinator.busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isProvisioning ? 'Create Local Sign-In' : 'Login'),
              ),
              const SizedBox(height: 12),
              Text(
                isProvisioning
                    ? 'There is no default password and no password recovery '
                          'backdoor. Store these credentials securely.'
                    : 'No session is remembered after the application closes.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, this.isError = false});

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
