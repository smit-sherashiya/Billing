import 'package:flutter/material.dart';

import '../../../shared/presentation/centered_auth_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../startup/application/app_coordinator.dart';
import '../domain/authentication_models.dart';

class SessionLockGate extends StatelessWidget {
  const SessionLockGate({
    required this.coordinator,
    required this.child,
    super.key,
  });

  final AppCoordinator coordinator;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: coordinator,
    builder: (context, _) {
      final locked = coordinator.sessionLocked;
      return Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            excluding: locked,
            child: ExcludeFocus(
              excluding: locked,
              child: IgnorePointer(ignoring: locked, child: child),
            ),
          ),
          if (locked)
            Navigator(
              key: const ValueKey('session-lock-navigator'),
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => _SessionLockOverlay(
                  key: const Key('session-lock-overlay'),
                  coordinator: coordinator,
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _SessionLockOverlay extends StatefulWidget {
  const _SessionLockOverlay({required this.coordinator, super.key});

  final AppCoordinator coordinator;

  @override
  State<_SessionLockOverlay> createState() => _SessionLockOverlayState();
}

class _SessionLockOverlayState extends State<_SessionLockOverlay> {
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (widget.coordinator.busy) return;
    if (_passwordController.text.isEmpty) {
      setState(() => _error = 'Enter your password to unlock SpeedyBill.');
      _passwordFocusNode.requestFocus();
      return;
    }

    final result = await widget.coordinator.unlock(
      password: _passwordController.text,
    );
    if (!mounted || !widget.coordinator.sessionLocked) return;

    _passwordController.clear();
    setState(() {
      _error = switch (result.status) {
        AuthenticationStatus.temporarilyLocked =>
          'Too many failed attempts. Try again in '
              '${result.retryAfter?.inSeconds ?? 30} seconds.',
        _ => 'Invalid username or password',
      };
    });
    _passwordFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = widget.coordinator;
    final username = coordinator.currentUser?.username ?? '';
    return PopScope(
      canPop: false,
      child: CenteredAuthShell(
        title: 'SpeedyBill is locked',
        subtitle: 'Enter the password for $username to continue your work.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('session-lock-password'),
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              autofocus: true,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _unlock(),
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: SpeedySpacing.sm),
              Text(
                _error!,
                key: const Key('session-lock-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: SpeedySpacing.lg),
            FilledButton(
              key: const Key('session-unlock-action'),
              onPressed: coordinator.busy ? null : _unlock,
              child: coordinator.busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Unlock'),
            ),
            const SizedBox(height: SpeedySpacing.xs),
            TextButton(
              key: const Key('session-lock-logout-action'),
              onPressed: coordinator.busy ? null : coordinator.logout,
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
