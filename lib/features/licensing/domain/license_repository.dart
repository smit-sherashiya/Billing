import 'license_models.dart';

abstract interface class LicenseRepository {
  Future<LicenseRecord?> getCached();

  Future<void> save(LicenseRecord record);

  Future<void> clear();
}
