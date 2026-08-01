import 'package:flutter/foundation.dart';

import '../domain/license_models.dart';
import '../domain/license_service.dart';

class FakeLicenseService implements LicenseService {
  FakeLicenseService({this.forcedValidationStatus, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    if (kReleaseMode) {
      throw StateError(
        'The debug licence service cannot be constructed in release mode.',
      );
    }
  }

  static const developmentLicenseIdentifier = 'DBLT-ABCDE-FGHJK-MNPQR-STUVW';

  final LicenseStatus? forcedValidationStatus;
  final DateTime Function() _clock;

  @override
  bool get isConfigured => true;

  @override
  Future<LicenseValidationResult> activate({
    required String activationCode,
    required String deviceIdentifier,
  }) async {
    final checkedAt = _clock().toUtc();
    if (activationCode.trim().toUpperCase() != developmentLicenseIdentifier) {
      return LicenseValidationResult(
        status: LicenseStatus.invalid,
        checkedAt: checkedAt,
        message: 'The licence details could not be verified.',
        errorCode: 'invalid_activation',
      );
    }

    final record = LicenseRecord(
      licenseIdentifier: developmentLicenseIdentifier,
      status: LicenseStatus.active,
      registeredDeviceIdentifier: deviceIdentifier,
      registeredMobileNumber: '',
      activationDate: checkedAt,
      lastValidationDate: checkedAt,
    );
    return LicenseValidationResult(
      status: LicenseStatus.active,
      checkedAt: checkedAt,
      record: record,
    );
  }

  @override
  Future<LicenseValidationResult> validate({
    required LicenseRecord cachedRecord,
    required String deviceIdentifier,
  }) async {
    final checkedAt = _clock().toUtc();
    final licenseIdentifier = cachedRecord.licenseIdentifier;
    final status =
        forcedValidationStatus ??
        (licenseIdentifier == developmentLicenseIdentifier
            ? LicenseStatus.active
            : LicenseStatus.invalid);
    final record = LicenseRecord(
      licenseIdentifier: licenseIdentifier,
      status: status,
      registeredDeviceIdentifier: deviceIdentifier,
      registeredMobileNumber: '',
      activationDate: null,
      lastValidationDate: checkedAt,
      errorCode: status == LicenseStatus.active ? null : 'debug_forced_status',
    );
    return LicenseValidationResult(
      status: status,
      checkedAt: checkedAt,
      record: record,
      message: _messageFor(status),
      errorCode: record.errorCode,
    );
  }

  String? _messageFor(LicenseStatus status) {
    return switch (status) {
      LicenseStatus.active => null,
      LicenseStatus.suspended =>
        'This lifetime licence has been suspended by the licence server.',
      LicenseStatus.revoked =>
        'This lifetime licence has been revoked by the licence server.',
      LicenseStatus.deviceMismatch =>
        'This licence is registered to a different computer.',
      LicenseStatus.networkUnavailable =>
        'The licence server could not be reached. No local data was changed.',
      LicenseStatus.serverError =>
        'The licence server returned an unexpected error.',
      LicenseStatus.invalid => 'The licence is invalid.',
      LicenseStatus.notActivated => 'This computer is not activated.',
    };
  }
}
