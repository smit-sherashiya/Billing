import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_repository.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile.dart';
import 'package:dreamt_billing/features/business_profile/domain/business_profile_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:dreamt_billing/features/licensing/domain/license_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_service.dart';
import 'package:dreamt_billing/features/startup/application/app_coordinator.dart';

class TestAuthenticationRepository implements AuthenticationRepository {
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
  }) async => AuthenticationResult(
    status: AuthenticationStatus.success,
    user: AuthenticatedUser(id: 1, username: username),
  );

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

class TestBusinessProfileRepository implements BusinessProfileRepository {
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
  Future<bool> hasCompleteProfile() async => true;

  @override
  Future<void> saveDraft(BusinessProfileData data) async {}

  @override
  Future<BusinessProfileVersion> restoreVersion(int versionId) =>
      throw UnimplementedError();
}

class TestLicenseRepository implements LicenseRepository {
  @override
  Future<void> clear() async {}

  @override
  Future<LicenseRecord?> getCached() async => null;

  @override
  Future<void> save(LicenseRecord record) async {}
}

class TestLicenseService implements LicenseService {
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

AppCoordinator testCoordinator({bool authenticated = true}) {
  final coordinator = AppCoordinator(
    licenseService: TestLicenseService(),
    licenseRepository: TestLicenseRepository(),
    deviceIdentityService: const FixedDeviceIdentityService('test-device'),
    authenticationRepository: TestAuthenticationRepository(),
    businessProfileRepository: TestBusinessProfileRepository(),
  );
  coordinator.initialized = true;
  coordinator.licenseStatus = LicenseStatus.active;
  coordinator.hasProvisionedUser = true;
  coordinator.authenticated = authenticated;
  coordinator.currentUser = authenticated
      ? const AuthenticatedUser(id: 1, username: 'owner')
      : null;
  coordinator.profileComplete = true;
  return coordinator;
}
