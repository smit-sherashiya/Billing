import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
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
