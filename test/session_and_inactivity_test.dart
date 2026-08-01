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
    required String licenseIdentifier,
    required String mobileNumber,
    required String deviceIdentifier,
  }) => throw UnimplementedError();

  @override
  Future<LicenseValidationResult> validate({
    required String licenseIdentifier,
    required String deviceIdentifier,
  }) => throw UnimplementedError();
}

AppCoordinator _coordinator({
  Duration? timeout,
  Future<void> Function()? onAuthenticated,
}) {
  return AppCoordinator(
    licenseService: _LicenseService(),
    licenseRepository: _LicenseRepository(),
    deviceIdentityService: const FixedDeviceIdentityService('test-device'),
    authenticationRepository: _AuthRepository(),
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

  test('inactivity timer locks and clears the in-memory session', () async {
    final coordinator = _coordinator(timeout: const Duration(milliseconds: 20));
    addTearDown(coordinator.dispose);
    await coordinator.login(username: 'owner', password: 'test');

    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(coordinator.authenticated, isFalse);
    expect(coordinator.currentUser, isNull);
    expect(coordinator.statusMessage, contains('inactivity'));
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
