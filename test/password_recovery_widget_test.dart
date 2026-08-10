import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/features/authentication/domain/password_policy.dart';
import 'package:dreamt_billing/features/authentication/domain/password_recovery_models.dart';
import 'package:dreamt_billing/features/authentication/domain/password_recovery_service.dart';
import 'package:dreamt_billing/features/authentication/presentation/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets(
    'Forgot password follows focused steps and never auto-authenticates',
    (tester) async {
      final coordinator = testCoordinator(authenticated: false)
        ..hasProvisionedUser = true;
      final recovery = _WidgetRecoveryService();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appCoordinatorProvider.overrideWith((ref) => coordinator),
            passwordRecoveryServiceProvider.overrideWithValue(recovery),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      expect(find.text('Forgot password?'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, ' OWNER ');
      await tester.tap(find.byKey(const Key('forgot-password-action')));
      await tester.pumpAndSettle();
      expect(find.text('Verify this installation'), findsOneWidget);

      await tester.tap(find.byKey(const Key('create-recovery-request')));
      await tester.pumpAndSettle();
      expect(recovery.requestedUsername, ' OWNER ');
      expect(find.text('RCV-WIDGET12'), findsOneWidget);
      expect(find.textContaining('does not prove ownership'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('continue-to-recovery-code')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('continue-to-recovery-code')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('recovery-code-field')),
        'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
      );
      await tester.enterText(
        find.byKey(const Key('recovery-new-password-field')),
        '1234567',
      );
      await tester.enterText(
        find.byKey(const Key('recovery-confirm-password-field')),
        '1234567',
      );
      await tester.ensureVisible(
        find.byKey(const Key('change-recovered-password')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('change-recovered-password')));
      await tester.pump();
      expect(find.text(PasswordPolicy.minimumLengthMessage), findsOneWidget);
      expect(recovery.redeemCalls, 0);

      await tester.enterText(
        find.byKey(const Key('recovery-new-password-field')),
        '12345678',
      );
      await tester.enterText(
        find.byKey(const Key('recovery-confirm-password-field')),
        '87654321',
      );
      await tester.ensureVisible(
        find.byKey(const Key('change-recovered-password')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('change-recovered-password')));
      await tester.pump();
      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(recovery.redeemCalls, 0);

      await tester.enterText(
        find.byKey(const Key('recovery-confirm-password-field')),
        '12345678',
      );
      await tester.ensureVisible(
        find.byKey(const Key('change-recovered-password')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('change-recovered-password')));
      await tester.pumpAndSettle();
      expect(recovery.redeemCalls, 1);
      expect(recovery.newPassword, '12345678');
      expect(find.text('Password changed successfully'), findsOneWidget);
      expect(coordinator.authenticated, isFalse);

      await tester.tap(find.byKey(const Key('return-to-login')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Password changed successfully'), findsOneWidget);
      expect(coordinator.authenticated, isFalse);
    },
  );

  testWidgets(
    'offline recovery displays only the safe online-required message',
    (tester) async {
      final coordinator = testCoordinator(authenticated: false)
        ..hasProvisionedUser = true;
      final recovery = _WidgetRecoveryService(
        createFailure: const PasswordRecoveryException(
          PasswordRecoveryFailure.internetRequired,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appCoordinatorProvider.overrideWith((ref) => coordinator),
            passwordRecoveryServiceProvider.overrideWithValue(recovery),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(find.byType(TextFormField).first, 'owner');
      await tester.tap(find.byKey(const Key('forgot-password-action')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('create-recovery-request')));
      await tester.pumpAndSettle();

      expect(
        find.text('Internet connection required for password recovery'),
        findsOneWidget,
      );
      expect(find.textContaining('device'), findsNothing);
      expect(find.textContaining('licence'), findsNothing);
      expect(find.textContaining('database'), findsNothing);
    },
  );
}

class _WidgetRecoveryService implements PasswordRecoveryService {
  _WidgetRecoveryService({this.createFailure});

  final PasswordRecoveryException? createFailure;
  String? requestedUsername;
  String? newPassword;
  int redeemCalls = 0;

  @override
  Future<void> discardLocalChallenge(
    PasswordRecoveryChallenge challenge,
  ) async {}

  @override
  Future<PasswordRecoveryChallenge> createRequest({
    required String username,
  }) async {
    requestedUsername = username;
    final failure = createFailure;
    if (failure != null) throw failure;
    final now = DateTime.now().toUtc();
    return PasswordRecoveryChallenge(
      recoveryRequestId: 'recovery_${'w' * 24}',
      supportReference: 'RCV-WIDGET12',
      userId: 1,
      normalizedUsername: 'owner',
      usernameBinding: 'u' * 43,
      requestNonce: 'n' * 43,
      licenceIdentifier: 'SPBL-WIDGET-LICENCE',
      licenceTokenVersion: 1,
      applicationVersion: '1.0.0+1',
      requestExpiresAt: now.add(const Duration(hours: 24)),
      createdAt: now,
    );
  }

  @override
  Future<void> redeemAndReset({
    required PasswordRecoveryChallenge challenge,
    required String authorizationCode,
    required String newPassword,
    required String confirmedPassword,
  }) async {
    redeemCalls++;
    this.newPassword = newPassword;
  }
}
