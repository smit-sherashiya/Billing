import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/license_models.dart';
import '../domain/license_repository.dart';

class DriftLicenseRepository implements LicenseRepository {
  DriftLicenseRepository(this._database);

  static const _singletonId = 1;
  final AppDatabase _database;

  @override
  Future<void> clear() async {
    await (_database.delete(
      _database.licenceCache,
    )..where((row) => row.id.equals(_singletonId))).go();
  }

  @override
  Future<LicenseRecord?> getCached() async {
    final row = await (_database.select(
      _database.licenceCache,
    )..where((item) => item.id.equals(_singletonId))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    return LicenseRecord(
      licenseIdentifier: row.licenceIdentifier,
      status: LicenseStatus.values.firstWhere(
        (status) => status.name == row.status,
        orElse: () => LicenseStatus.invalid,
      ),
      registeredDeviceIdentifier: row.registeredDeviceIdentifier,
      registeredMobileNumber: row.registeredMobileNumber,
      activationDate: row.activationDate,
      lastValidationDate: row.lastValidationDate,
      errorCode: row.lastErrorCode,
      signedPayload: row.signedPayload,
      signedSignature: row.signedSignature,
      signingKeyId: row.signingKeyId,
      offlineValidUntil: row.offlineValidUntil,
      lastTrustedServerTime: row.lastTrustedServerTime,
      lastAcceptedLocalTime: row.lastAcceptedLocalTime,
      tokenVersion: row.tokenVersion,
      minimumSupportedAppVersion: row.minimumSupportedAppVersion,
      tokenId: row.tokenId,
    );
  }

  @override
  Future<void> save(LicenseRecord record) async {
    await _database
        .into(_database.licenceCache)
        .insertOnConflictUpdate(
          LicenceCacheCompanion.insert(
            id: const Value(_singletonId),
            licenceIdentifier: record.licenseIdentifier,
            status: record.status.name,
            registeredDeviceIdentifier: record.registeredDeviceIdentifier,
            registeredMobileNumber: record.registeredMobileNumber,
            activationDate: Value(record.activationDate),
            lastValidationDate: Value(record.lastValidationDate),
            lastErrorCode: Value(record.errorCode),
            signedPayload: Value(record.signedPayload),
            signedSignature: Value(record.signedSignature),
            signingKeyId: Value(record.signingKeyId),
            offlineValidUntil: Value(record.offlineValidUntil),
            lastTrustedServerTime: Value(record.lastTrustedServerTime),
            lastAcceptedLocalTime: Value(record.lastAcceptedLocalTime),
            tokenVersion: Value(record.tokenVersion),
            minimumSupportedAppVersion: Value(
              record.minimumSupportedAppVersion,
            ),
            tokenId: Value(record.tokenId),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }
}
