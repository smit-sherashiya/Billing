enum LicenseStatus {
  notActivated,
  active,
  suspended,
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
    this.signedPayload,
    this.signedSignature,
    this.signingKeyId,
    this.offlineValidUntil,
    this.lastTrustedServerTime,
    this.lastAcceptedLocalTime,
    this.tokenVersion,
    this.minimumSupportedAppVersion,
    this.tokenId,
  });

  final String licenseIdentifier;
  final LicenseStatus status;
  final String registeredDeviceIdentifier;
  final String registeredMobileNumber;
  final DateTime? activationDate;
  final DateTime? lastValidationDate;
  final String? errorCode;
  final String? signedPayload;
  final String? signedSignature;
  final String? signingKeyId;
  final DateTime? offlineValidUntil;
  final DateTime? lastTrustedServerTime;
  final DateTime? lastAcceptedLocalTime;
  final int? tokenVersion;
  final String? minimumSupportedAppVersion;
  final String? tokenId;

  bool get hasSignedEntitlement =>
      signedPayload != null && signedSignature != null && signingKeyId != null;

  LicenseRecord copyWith({
    LicenseStatus? status,
    DateTime? lastValidationDate,
    String? errorCode,
    DateTime? lastAcceptedLocalTime,
  }) {
    return LicenseRecord(
      licenseIdentifier: licenseIdentifier,
      status: status ?? this.status,
      registeredDeviceIdentifier: registeredDeviceIdentifier,
      registeredMobileNumber: registeredMobileNumber,
      activationDate: activationDate,
      lastValidationDate: lastValidationDate ?? this.lastValidationDate,
      errorCode: errorCode,
      signedPayload: signedPayload,
      signedSignature: signedSignature,
      signingKeyId: signingKeyId,
      offlineValidUntil: offlineValidUntil,
      lastTrustedServerTime: lastTrustedServerTime,
      lastAcceptedLocalTime:
          lastAcceptedLocalTime ?? this.lastAcceptedLocalTime,
      tokenVersion: tokenVersion,
      minimumSupportedAppVersion: minimumSupportedAppVersion,
      tokenId: tokenId,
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
    this.usedOfflineGrace = false,
  });

  final LicenseStatus status;
  final DateTime checkedAt;
  final LicenseRecord? record;
  final String? message;
  final String? errorCode;
  final bool usedOfflineGrace;

  bool get isActive => status == LicenseStatus.active;
}
