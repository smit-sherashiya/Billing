enum LicenseStatus {
  notActivated,
  active,
  revoked,
  deviceMismatch,
  networkUnavailable,
  invalid,
  serverError,
}

class LicenseRecord {
  const LicenseRecord({
    required this.licenseIdentifier,
    required this.status,
    required this.registeredDeviceIdentifier,
    required this.registeredMobileNumber,
    required this.activationDate,
    required this.lastValidationDate,
    this.errorCode,
  });

  final String licenseIdentifier;
  final LicenseStatus status;
  final String registeredDeviceIdentifier;
  final String registeredMobileNumber;
  final DateTime? activationDate;
  final DateTime? lastValidationDate;
  final String? errorCode;

  LicenseRecord copyWith({
    LicenseStatus? status,
    DateTime? lastValidationDate,
    String? errorCode,
  }) {
    return LicenseRecord(
      licenseIdentifier: licenseIdentifier,
      status: status ?? this.status,
      registeredDeviceIdentifier: registeredDeviceIdentifier,
      registeredMobileNumber: registeredMobileNumber,
      activationDate: activationDate,
      lastValidationDate: lastValidationDate ?? this.lastValidationDate,
      errorCode: errorCode,
    );
  }
}

class LicenseValidationResult {
  const LicenseValidationResult({
    required this.status,
    required this.checkedAt,
    this.record,
    this.message,
    this.errorCode,
  });

  final LicenseStatus status;
  final DateTime checkedAt;
  final LicenseRecord? record;
  final String? message;
  final String? errorCode;

  bool get isActive => status == LicenseStatus.active;
}
