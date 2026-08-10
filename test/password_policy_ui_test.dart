import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/features/authentication/domain/password_policy.dart';
import 'package:dreamt_billing/features/authentication/presentation/login_screen.dart';
import 'package:dreamt_billing/shared/presentation/account/change_password_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('first-user setup rejects seven and accepts eight characters', (
    tester,
  ) async {
    final coordinator = testCoordinator(authenticated: false)
      ..hasProvisionedUser = false
      ..profileComplete = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appCoordinatorProvider.overrideWith((ref) => coordinator)],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'owner');
    await tester.enterText(find.byType(TextFormField).at(1), '1234567');
    await tester.enterText(find.byType(TextFormField).at(2), '1234567');
    await tester.tap(find.text('Create Local Sign-In'));
    await tester.pump();

    expect(
      find.text('Use at least ${PasswordPolicy.minimumLength} characters.'),
      findsOneWidget,
    );
    expect(coordinator.hasProvisionedUser, isFalse);

    await tester.enterText(find.byType(TextFormField).at(1), '12345678');
    await tester.enterText(find.byType(TextFormField).at(2), '12345678');
    await tester.ensureVisible(find.text('Create Local Sign-In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Local Sign-In'));
    await tester.pumpAndSettle();

    expect(coordinator.hasProvisionedUser, isTrue);
    expect(coordinator.authenticated, isTrue);
  });

  testWidgets('Change Password rejects seven and accepts eight characters', (
    tester,
  ) async {
    PasswordChangeRequest? request;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                request = await showChangePasswordPrompt(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('current-password-field')),
      'current-password',
    );
    await tester.enterText(
      find.byKey(const Key('new-password-field')),
      '1234567',
    );
    await tester.enterText(
      find.byKey(const Key('confirm-password-field')),
      '1234567',
    );
    await tester.tap(find.byKey(const Key('confirm-password-change')));
    await tester.pump();

    expect(find.text(PasswordPolicy.minimumLengthMessage), findsOneWidget);
    expect(request, isNull);

    await tester.enterText(
      find.byKey(const Key('new-password-field')),
      '12345678',
    );
    await tester.enterText(
      find.byKey(const Key('confirm-password-field')),
      '12345678',
    );
    await tester.tap(find.byKey(const Key('confirm-password-change')));
    await tester.pumpAndSettle();

    expect(request?.currentPassword, 'current-password');
    expect(request?.newPassword, '12345678');
  });
}
