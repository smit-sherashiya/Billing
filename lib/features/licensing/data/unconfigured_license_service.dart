import '../domain/license_models.dart';
import '../domain/license_service.dart';

class UnconfiguredLicenseService implements LicenseService {
  static const configurationErrorCode = 'license_service_not_configured';

  @override
  bool get isConfigured => false;

  @override
  Future<LicenseValidationResult> activate({
    required String licenseIdentifier,
    required String mobileNumber,
    required String deviceIdentifier,
  }) async {
    return _configurationFailure();
  }

  @override
  Future<LicenseValidationResult> validate({
    required String licenseIdentifier,
    required String deviceIdentifier,
  }) async {
    return _configurationFailure();
  }

  LicenseValidationResult _configurationFailure() {
    return LicenseValidationResult(
      status: LicenseStatus.serverError,
      checkedAt: DateTime.now().toUtc(),
      message:
          'Release licence validation is not configured. '
          'Connect the approved licence API before distribution.',
      errorCode: configurationErrorCode,
    );
  }
}
