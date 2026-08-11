import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_repository.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:dreamt_billing/features/licensing/domain/license_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_service.dart';
import 'package:dreamt_billing/features/startup/application/app_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

class _AuthRepository implements AuthenticationRepository {
  static const validPassword = 'test';
  int authenticationAttempts = 0;

  @override
  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async => true;

  @override
  Future<AuthenticationResult> authenticate({
    required String username,
    required String password,
  }) async {
    authenticationAttempts++;
    if (password != validPassword) {
      return const AuthenticationResult(
        status: AuthenticationStatus.invalidCredentials,
      );
    }
    return AuthenticationResult(
      status: AuthenticationStatus.success,
      user: AuthenticatedUser(id: 1, username: username),
    );
  }

  @override
  Future<bool> confirmPassword({
    required int userId,
    required String password,
  }) async => true;

  @override
  Future<bool> hasProvisionedUser() async => true;

  @override
  Future<AuthenticatedUser> provisionInitialUser({
    required String username,
    required String password,
  }) async => AuthenticatedUser(id: 1, username: username);
}

class _ProfileRepository implements BusinessProfileRepository {
  @override
  Future<BusinessProfileVersion> completeInitialSetup(
    BusinessProfileData data,
  ) => throw UnimplementedError();

  @override
  Future<BusinessProfileVersion> createNewVersion(BusinessProfileData data) =>
      throw UnimplementedError();

  @override
  Future<BusinessProfileVersion?> getActive() async => null;

  @override
  Future<BusinessProfileVersion?> getDraft() async => null;

  @override
  Future<List<BusinessProfileVersion>> getVersionHistory() async => [];

  @override
  Future<bool> hasCompleteProfile() async => false;

  @override
  Future<void> saveDraft(BusinessProfileData data) async {}

  @override
  Future<BusinessProfileVersion> restoreVersion(int versionId) =>
      throw UnimplementedError();
}

class _LicenseRepository implements LicenseRepository {
  @override
  Future<void> clear() async {}

  @override
  Future<LicenseRecord?> getCached() async => null;

  @override
  Future<void> save(LicenseRecord record) async {}
}

class _LicenseService implements LicenseService {
  @override
  bool get isConfigured => true;

  @override
  Future<LicenseValidationResult> activate({
    required String activationCode,
    required String deviceIdentifier,
  }) => throw UnimplementedError();

  @override
  Future<LicenseValidationResult> validate({
    required LicenseRecord cachedRecord,
    required String deviceIdentifier,
  }) => throw UnimplementedError();
}

AppCoordinator _coordinator({
  Duration? timeout,
  Future<void> Function()? onAuthenticated,
  AuthenticationRepository? authenticationRepository,
}) {
  return AppCoordinator(
    licenseService: _LicenseService(),
    licenseRepository: _LicenseRepository(),
    deviceIdentityService: const FixedDeviceIdentityService('test-device'),
    authenticationRepository: authenticationRepository ?? _AuthRepository(),
    businessProfileRepository: _ProfileRepository(),
    inactivityTimeout: timeout ?? const Duration(minutes: 10),
    onAuthenticated: onAuthenticated,
  );
}

void main() {
  test('session clearing requires login again', () async {
    final coordinator = _coordinator();
    addTearDown(coordinator.dispose);
    await coordinator.login(username: 'owner', password: 'test');
    expect(coordinator.authenticated, isTrue);

    coordinator.clearSessionOnClose();

    expect(coordinator.authenticated, isFalse);
    expect(coordinator.currentUser, isNull);
  });

  test('default inactivity timeout is ten minutes', () {
    final coordinator = _coordinator();
    addTearDown(coordinator.dispose);
    expect(coordinator.inactivityTimeout, const Duration(minutes: 10));
  });

  test(
    'inactivity timer locks without clearing the in-memory session',
    () async {
      final coordinator = _coordinator(
        timeout: const Duration(milliseconds: 20),
      );
      addTearDown(coordinator.dispose);
      await coordinator.login(username: 'owner', password: 'test');

      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(coordinator.sessionLocked, isTrue);
      expect(coordinator.authenticated, isTrue);
      expect(coordinator.currentUser?.username, 'owner');
      expect(coordinator.statusMessage, contains('inactivity'));
    },
  );

  test('activity resets the inactivity timer', () async {
    final coordinator = _coordinator(timeout: const Duration(milliseconds: 40));
    addTearDown(coordinator.dispose);
    await coordinator.login(username: 'owner', password: 'test');

    await Future<void>.delayed(const Duration(milliseconds: 25));
    coordinator.recordActivity();
    await Future<void>.delayed(const Duration(milliseconds: 25));

    expect(coordinator.sessionLocked, isFalse);

    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(coordinator.sessionLocked, isTrue);
  });

  test(
    'wrong password stays locked and successful unlock resets timer',
    () async {
      final authenticationRepository = _AuthRepository();
      final coordinator = _coordinator(
        timeout: const Duration(milliseconds: 40),
        authenticationRepository: authenticationRepository,
      );
      addTearDown(coordinator.dispose);
      await coordinator.login(username: 'owner', password: 'test');
      coordinator.lockNow();

      final failure = await coordinator.unlock(password: 'wrong');

      expect(failure.status, AuthenticationStatus.invalidCredentials);
      expect(coordinator.sessionLocked, isTrue);
      expect(coordinator.authenticated, isTrue);

      final success = await coordinator.unlock(password: 'test');

      expect(success.isSuccess, isTrue);
      expect(coordinator.sessionLocked, isFalse);
      expect(coordinator.currentUser?.username, 'owner');
      expect(authenticationRepository.authenticationAttempts, 3);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(coordinator.sessionLocked, isFalse);
    },
  );

  test('explicit logout from a lock clears the full session', () async {
    final coordinator = _coordinator();
    addTearDown(coordinator.dispose);
    await coordinator.login(username: 'owner', password: 'test');
    coordinator.lockNow();

    coordinator.logout();

    expect(coordinator.sessionLocked, isFalse);
    expect(coordinator.authenticated, isFalse);
    expect(coordinator.currentUser, isNull);
  });

  test('successful login starts eligible automatic backup work', () async {
    var starts = 0;
    final coordinator = _coordinator(
      onAuthenticated: () async {
        starts++;
      },
    );
    addTearDown(coordinator.dispose);

    await coordinator.login(username: 'owner', password: 'test');
    await Future<void>.delayed(Duration.zero);

    expect(starts, 1);
  });
}
