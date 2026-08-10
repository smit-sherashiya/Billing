import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
import 'package:dreamt_billing/features/authentication/domain/password_policy.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FastTestHasher implements PasswordHasher {
  @override
  Future<String> hash(String password) async => 'test-hash:$password';

  @override
  Future<bool> verify(String password, String encodedHash) async =>
      encodedHash == 'test-hash:$password';
}

void main() {
  late AppDatabase database;
  late DateTime now;
  late DriftAuthenticationRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 7, 30, 12);
    repository = DriftAuthenticationRepository(
      database,
      _FastTestHasher(),
      clock: () => now,
    );
  });

  tearDown(() => database.close());

  test(
    'local password verification succeeds with correct credentials',
    () async {
      await repository.provisionInitialUser(
        username: 'owner',
        password: 'test password only',
      );

      final result = await repository.authenticate(
        username: 'owner',
        password: 'test password only',
      );

      expect(result.status, AuthenticationStatus.success);
      expect(result.user?.username, 'owner');
    },
  );

  test('initial-user password minimum is exactly eight characters', () async {
    await expectLater(
      repository.provisionInitialUser(username: 'owner', password: '1234567'),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          PasswordPolicy.minimumLengthMessage,
        ),
      ),
    );

    final user = await repository.provisionInitialUser(
      username: 'owner',
      password: '12345678',
    );
    final result = await repository.authenticate(
      username: user.username,
      password: '12345678',
    );

    expect(PasswordPolicy.minimumLength, 8);
    expect(result.status, AuthenticationStatus.success);
  });

  test('Change Password rejects seven and accepts eight characters', () async {
    final user = await repository.provisionInitialUser(
      username: 'owner',
      password: 'current8',
    );

    await expectLater(
      repository.changePassword(
        userId: user.id,
        currentPassword: 'current8',
        newPassword: '1234567',
      ),
      throwsA(isA<FormatException>()),
    );
    expect(
      await repository.changePassword(
        userId: user.id,
        currentPassword: 'current8',
        newPassword: '87654321',
      ),
      isTrue,
    );
    expect(
      (await repository.authenticate(
        username: 'owner',
        password: '87654321',
      )).status,
      AuthenticationStatus.success,
    );
  });

  test(
    'authentication still verifies an existing shorter stored password',
    () async {
      await database
          .into(database.appUsers)
          .insert(
            AppUsersCompanion.insert(
              username: 'legacy-owner',
              passwordHash: 'test-hash:legacy7',
              createdAt: now,
              updatedAt: now,
            ),
          );

      final result = await repository.authenticate(
        username: 'legacy-owner',
        password: 'legacy7',
      );

      expect(result.status, AuthenticationStatus.success);
    },
  );

  test('incorrect password returns generic invalid status', () async {
    await repository.provisionInitialUser(
      username: 'owner',
      password: 'test password only',
    );

    final result = await repository.authenticate(
      username: 'owner',
      password: 'wrong password',
    );

    expect(result.status, AuthenticationStatus.invalidCredentials);
    expect(result.user, isNull);
  });

  test('repeated failed logins temporarily lock authentication', () async {
    await repository.provisionInitialUser(
      username: 'owner',
      password: 'test password only',
    );

    AuthenticationResult? result;
    for (
      var attempt = 0;
      attempt < DriftAuthenticationRepository.maximumAttempts;
      attempt++
    ) {
      result = await repository.authenticate(
        username: 'owner',
        password: 'wrong password',
      );
    }
    expect(result?.status, AuthenticationStatus.temporarilyLocked);

    final stillLocked = await repository.authenticate(
      username: 'owner',
      password: 'test password only',
    );
    expect(stillLocked.status, AuthenticationStatus.temporarilyLocked);

    now = now.add(DriftAuthenticationRepository.lockDuration);
    final afterDelay = await repository.authenticate(
      username: 'owner',
      password: 'test password only',
    );
    expect(afterDelay.status, AuthenticationStatus.success);
  });
}
