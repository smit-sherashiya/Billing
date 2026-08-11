import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../../core/services/device_identity_service.dart';
import '../../authentication/domain/authentication_models.dart';
import '../../authentication/domain/authentication_repository.dart';
import '../../business_profile/domain/business_profile.dart';
import '../../business_profile/domain/business_profile_repository.dart';
import '../../licensing/domain/license_models.dart';
import '../../licensing/domain/license_repository.dart';
import '../../licensing/domain/license_service.dart';
import '../../managed_assets/domain/managed_asset_repository.dart';
import '../../user_profile/domain/user_profile.dart';
import '../../user_profile/domain/user_profile_repository.dart';
import 'startup_route_resolver.dart';

class AppCoordinator extends ChangeNotifier {
  AppCoordinator({
    required LicenseService licenseService,
    required LicenseRepository licenseRepository,
    required DeviceIdentityService deviceIdentityService,
    required AuthenticationRepository authenticationRepository,
    required BusinessProfileRepository businessProfileRepository,
    UserProfileRepository? userProfileRepository,
    ManagedAssetRepository? managedAssetRepository,
    this.inactivityTimeout = const Duration(minutes: 10),
    Future<void> Function()? onAuthenticated,
  }) : _licenseService = licenseService,
       _licenseRepository = licenseRepository,
       _deviceIdentityService = deviceIdentityService,
       _authenticationRepository = authenticationRepository,
       _businessProfileRepository = businessProfileRepository,
       _userProfileRepository = userProfileRepository,
       _managedAssetRepository = managedAssetRepository,
       _onAuthenticated = onAuthenticated;

  final LicenseService _licenseService;
  final LicenseRepository _licenseRepository;
  final DeviceIdentityService _deviceIdentityService;
  final AuthenticationRepository _authenticationRepository;
  final BusinessProfileRepository _businessProfileRepository;
  final UserProfileRepository? _userProfileRepository;
  final ManagedAssetRepository? _managedAssetRepository;
  final Future<void> Function()? _onAuthenticated;
  final Duration inactivityTimeout;

  bool initialized = false;
  bool busy = false;
  bool hasProvisionedUser = false;
  bool authenticated = false;
  bool sessionLocked = false;
  bool profileComplete = false;
  LicenseStatus licenseStatus = LicenseStatus.notActivated;
  String? statusMessage;
  String? errorCode;
  String? deviceIdentifier;
  AuthenticatedUser? currentUser;
  BusinessProfileVersion? activeProfile;
  UserProfileRevision? currentUserProfile;
  Uint8List? currentUserPhotoBytes;
  Timer? _inactivityTimer;

  StartupRouteSnapshot get routeSnapshot => StartupRouteSnapshot(
    initialized: initialized,
    licenseStatus: licenseStatus,
    authenticated: authenticated,
    profileComplete: profileComplete,
    hasStartupError: errorCode == 'startup_failure',
  );

  Future<void> initialize() async {
    initialized = false;
    busy = true;
    statusMessage = null;
    errorCode = null;
    authenticated = false;
    sessionLocked = false;
    currentUser = null;
    currentUserProfile = null;
    currentUserPhotoBytes = null;
    _cancelInactivityTimer();
    notifyListeners();

    try {
      deviceIdentifier = await _deviceIdentityService.getDeviceIdentifier();
      if (!_licenseService.isConfigured) {
        licenseStatus = LicenseStatus.serverError;
        errorCode = 'license_service_not_configured';
        statusMessage =
            'Release licence validation is not configured. Connect the '
            'approved licence API before distribution.';
        hasProvisionedUser = await _authenticationRepository
            .hasProvisionedUser();
        profileComplete = await _businessProfileRepository.hasCompleteProfile();
        return;
      }
      final cached = await _licenseRepository.getCached();
      if (cached == null) {
        licenseStatus = LicenseStatus.notActivated;
      } else if (cached.registeredDeviceIdentifier != deviceIdentifier) {
        licenseStatus = LicenseStatus.deviceMismatch;
        statusMessage = 'This licence belongs to a different computer.';
        errorCode = 'local_device_mismatch';
      } else {
        final result = await _licenseService.validate(
          cachedRecord: cached,
          deviceIdentifier: deviceIdentifier!,
        );
        licenseStatus = result.status;
        statusMessage = result.message;
        errorCode = result.errorCode;
        if (result.record != null) {
          await _licenseRepository.save(result.record!);
        }
      }

      hasProvisionedUser = await _authenticationRepository.hasProvisionedUser();
      profileComplete = await _businessProfileRepository.hasCompleteProfile();
      if (profileComplete) {
        activeProfile = await _businessProfileRepository.getActive();
      }
    } catch (_) {
      errorCode = 'startup_failure';
      statusMessage =
          'SpeedyBill could not safely open its local data or device '
          'identity. No data was deleted. Review the local files and try again.';
    } finally {
      busy = false;
      initialized = true;
      notifyListeners();
    }
  }

  Future<bool> activate({required String activationCode}) async {
    final deviceId = deviceIdentifier;
    if (deviceId == null) {
      statusMessage = 'The Windows device identifier is unavailable.';
      notifyListeners();
      return false;
    }
    _setBusy();
    try {
      final result = await _licenseService.activate(
        activationCode: activationCode.trim(),
        deviceIdentifier: deviceId,
      );
      licenseStatus = result.status;
      statusMessage = result.message;
      errorCode = result.errorCode;
      if (result.record != null) {
        await _licenseRepository.save(result.record!);
      }
      if (result.isActive) {
        hasProvisionedUser = await _authenticationRepository
            .hasProvisionedUser();
      }
      return result.isActive;
    } catch (_) {
      licenseStatus = LicenseStatus.serverError;
      statusMessage = 'Licence activation failed safely. Please try again.';
      errorCode = 'activation_failure';
      return false;
    } finally {
      _clearBusy();
    }
  }

  bool beginLicenseActivation() {
    if (busy || licenseStatus != LicenseStatus.invalid) {
      return false;
    }
    licenseStatus = LicenseStatus.notActivated;
    statusMessage = null;
    errorCode = null;
    notifyListeners();
    return true;
  }

  Future<AuthenticationResult> login({
    required String username,
    required String password,
  }) async {
    _setBusy(clearMessage: true);
    try {
      final result = await _authenticationRepository.authenticate(
        username: username,
        password: password,
      );
      if (result.isSuccess) {
        currentUser = result.user;
        await refreshUserProfile(notify: false);
        authenticated = true;
        sessionLocked = false;
        _armInactivityTimer();
        _startAuthenticatedWork();
      }
      return result;
    } finally {
      _clearBusy();
    }
  }

  Future<void> provisionInitialUser({
    required String username,
    required String password,
  }) async {
    _setBusy(clearMessage: true);
    try {
      currentUser = await _authenticationRepository.provisionInitialUser(
        username: username,
        password: password,
      );
      await refreshUserProfile(notify: false);
      hasProvisionedUser = true;
      authenticated = true;
      sessionLocked = false;
      _armInactivityTimer();
      _startAuthenticatedWork();
    } finally {
      _clearBusy();
    }
  }

  Future<void> saveProfileDraft(BusinessProfileData data) async {
    _setBusy(clearMessage: true);
    try {
      await _businessProfileRepository.saveDraft(data);
      statusMessage = 'Draft saved locally.';
    } finally {
      _clearBusy();
    }
  }

  Future<void> completeProfile(BusinessProfileData data) async {
    _setBusy(clearMessage: true);
    try {
      activeProfile = await _businessProfileRepository.completeInitialSetup(
        data,
      );
      profileComplete = true;
    } finally {
      _clearBusy();
    }
  }

  Future<bool> updateBusinessProfile({
    required BusinessProfileData data,
    required String passwordConfirmation,
  }) async {
    final user = currentUser;
    if (user == null) {
      return false;
    }
    _setBusy(clearMessage: true);
    try {
      final confirmed = await _authenticationRepository.confirmPassword(
        userId: user.id,
        password: passwordConfirmation,
      );
      if (!confirmed) {
        statusMessage = 'Password confirmation failed.';
        return false;
      }
      activeProfile = await _businessProfileRepository.createNewVersion(data);
      statusMessage =
          'Business profile version ${activeProfile!.versionNumber} saved.';
      _armInactivityTimer();
      return true;
    } finally {
      _clearBusy();
    }
  }

  Future<bool> restoreBusinessProfileVersion({
    required int versionId,
    required String passwordConfirmation,
  }) async {
    final user = currentUser;
    if (user == null) return false;
    _setBusy(clearMessage: true);
    try {
      final confirmed = await _authenticationRepository.confirmPassword(
        userId: user.id,
        password: passwordConfirmation,
      );
      if (!confirmed) {
        statusMessage = 'Password confirmation failed.';
        return false;
      }
      activeProfile = await _businessProfileRepository.restoreVersion(
        versionId,
      );
      statusMessage =
          'Business profile version ${activeProfile!.versionNumber} restored.';
      _armInactivityTimer();
      return true;
    } finally {
      _clearBusy();
    }
  }

  void recordActivity() {
    if (authenticated && !sessionLocked) {
      _armInactivityTimer();
    }
  }

  Future<AuthenticationResult> unlock({required String password}) async {
    final user = currentUser;
    if (!authenticated || !sessionLocked || user == null) {
      return const AuthenticationResult(
        status: AuthenticationStatus.invalidCredentials,
      );
    }

    _setBusy(clearMessage: true);
    try {
      final result = await _authenticationRepository.authenticate(
        username: user.username,
        password: password,
      );
      if (result.isSuccess && result.user?.id == user.id) {
        sessionLocked = false;
        statusMessage = null;
        _armInactivityTimer();
      }
      return result;
    } finally {
      _clearBusy();
    }
  }

  Future<void> refreshUserProfile({bool notify = true}) async {
    final user = currentUser;
    final profiles = _userProfileRepository;
    if (user == null || profiles == null) {
      currentUserProfile = null;
      currentUserPhotoBytes = null;
    } else {
      currentUserProfile = await profiles.getCurrent(user.id);
      currentUserPhotoBytes = await _managedAssetRepository?.getBytes(
        currentUserProfile?.data.photoAssetId,
      );
    }
    if (notify) notifyListeners();
  }

  void lockNow() {
    if (!authenticated || sessionLocked) {
      return;
    }
    sessionLocked = true;
    statusMessage = 'The application was locked due to inactivity.';
    _cancelInactivityTimer();
    notifyListeners();
  }

  void logout() {
    authenticated = false;
    sessionLocked = false;
    currentUser = null;
    currentUserProfile = null;
    currentUserPhotoBytes = null;
    statusMessage = null;
    _cancelInactivityTimer();
    notifyListeners();
  }

  void clearSessionOnClose() => logout();

  void clearStatusMessage() {
    statusMessage = null;
    notifyListeners();
  }

  void _armInactivityTimer() {
    _cancelInactivityTimer();
    _inactivityTimer = Timer(inactivityTimeout, lockNow);
  }

  void _cancelInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }

  void _startAuthenticatedWork() {
    final callback = _onAuthenticated;
    if (callback != null) {
      unawaited(callback());
    }
  }

  void _setBusy({bool clearMessage = false}) {
    busy = true;
    if (clearMessage) {
      statusMessage = null;
    }
    notifyListeners();
  }

  void _clearBusy() {
    busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelInactivityTimer();
    super.dispose();
  }
}
