import 'license_models.dart';

abstract interface class LicenseService {
  bool get isConfigured;

  Future<LicenseValidationResult> activate({
    required String activationCode,
    required String deviceIdentifier,
  });

  Future<LicenseValidationResult> validate({
    required LicenseRecord cachedRecord,
    required String deviceIdentifier,
  });
}
