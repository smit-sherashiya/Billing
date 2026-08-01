import 'license_models.dart';

abstract interface class LicenseService {
  bool get isConfigured;

  Future<LicenseValidationResult> activate({
    required String licenseIdentifier,
    required String mobileNumber,
    required String deviceIdentifier,
  });

  Future<LicenseValidationResult> validate({
    required String licenseIdentifier,
    required String deviceIdentifier,
  });
}
