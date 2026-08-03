import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../domain/license_models.dart';
import '../domain/license_service.dart';
import 'license_client_configuration.dart';
import 'license_http_transport.dart';
import 'signed_entitlement_verifier.dart';

class HttpLicenseService implements LicenseService {
  HttpLicenseService({
    required this.configuration,
    LicenseHttpTransport? transport,
    SignedEntitlementVerifier? verifier,
    DateTime Function()? clock,
    Future<void> Function(Duration)? delay,
    Uint8List Function(int)? randomBytes,
    this.requestTimeout = const Duration(seconds: 4),
    this.maximumRetries = 2,
    this.backwardClockTolerance = const Duration(minutes: 5),
  }) : _transport = transport ?? const DartIoLicenseHttpTransport(),
       _verifier = verifier ?? SignedEntitlementVerifier(configuration),
       _clock = clock ?? DateTime.now,
       _delay = delay ?? Future<void>.delayed,
       _randomBytes = randomBytes ?? _secureRandomBytes;

  factory HttpLicenseService.fromEnvironment() {
    final configuration = LicenseClientConfiguration.fromEnvironment();
    return HttpLicenseService(configuration: configuration);
  }

  final LicenseClientConfiguration configuration;
  final LicenseHttpTransport _transport;
  final SignedEntitlementVerifier _verifier;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _delay;
  final Uint8List Function(int) _randomBytes;
  final Duration requestTimeout;
  final int maximumRetries;
  final Duration backwardClockTolerance;

  @override
  bool get isConfigured => configuration.isConfigured;

  @override
  Future<LicenseValidationResult> activate({
    required String activationCode,
    required String deviceIdentifier,
  }) async {
    if (!isConfigured) return _configurationFailure();
    final normalized = _normalizeActivationCode(activationCode);
    if (normalized == null) {
      return _result(
        LicenseStatus.invalid,
        errorCode: 'invalid_activation',
        message: 'The licence details could not be verified.',
      );
    }
    final nonce = _nonce();
    try {
      final response = await _postWithRetry('/v1/licenses/activate', {
        'activation_code': normalized,
        'product_id': configuration.productId,
        'device_hash': deviceIdentifier,
        'application_version': configuration.applicationVersion,
        'request_nonce': nonce,
      });
      return _interpretOnlineResponse(
        response,
        deviceIdentifier: deviceIdentifier,
        nonce: nonce,
        previous: null,
      );
    } on LicenseNetworkException {
      return _result(
        LicenseStatus.networkUnavailable,
        errorCode: 'licence_network_unavailable',
        message: 'The licence server could not be reached. Try again online.',
      );
    } on Object {
      return _result(
        LicenseStatus.serverError,
        errorCode: 'licence_protocol_error',
      );
    }
  }

  @override
  Future<LicenseValidationResult> validate({
    required LicenseRecord cachedRecord,
    required String deviceIdentifier,
  }) async {
    if (!isConfigured) return _configurationFailure();
    final nonce = _nonce();
    try {
      final response = await _postWithRetry('/v1/licenses/validate', {
        'licence_id': cachedRecord.licenseIdentifier,
        'product_id': configuration.productId,
        'device_hash': deviceIdentifier,
        'application_version': configuration.applicationVersion,
        'request_nonce': nonce,
      });
      return _interpretOnlineResponse(
        response,
        deviceIdentifier: deviceIdentifier,
        nonce: nonce,
        previous: cachedRecord,
      );
    } on LicenseNetworkException {
      return _offlineFallback(cachedRecord, deviceIdentifier);
    } on Object {
      return _result(
        LicenseStatus.serverError,
        errorCode: 'licence_protocol_error',
      );
    }
  }

  Future<LicenseHttpResponse> _postWithRetry(
    String path,
    Map<String, Object?> body,
  ) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _transport.post(
          configuration.endpoint(path),
          body,
          timeout: requestTimeout,
        );
      } on LicenseNetworkException {
        if (attempt >= maximumRetries) rethrow;
        final exponentialMilliseconds = 150 * (1 << attempt);
        final jitter = _randomBytes(1).first % 100;
        await _delay(Duration(milliseconds: exponentialMilliseconds + jitter));
      }
    }
  }

  LicenseValidationResult _interpretOnlineResponse(
    LicenseHttpResponse response, {
    required String deviceIdentifier,
    required String nonce,
    required LicenseRecord? previous,
  }) {
    final now = _clock().toUtc();
    if (response.contentType != 'application/json') {
      return _result(
        LicenseStatus.serverError,
        errorCode: 'licence_protocol_error',
      );
    }
    if (response.statusCode == 404 ||
        response.statusCode == 400 ||
        response.statusCode == 422) {
      const errorCode = 'invalid_licence';
      return LicenseValidationResult(
        status: LicenseStatus.invalid,
        checkedAt: now,
        record: previous?.copyWith(
          status: LicenseStatus.invalid,
          lastValidationDate: now,
          errorCode: errorCode,
        ),
        errorCode: errorCode,
        message: 'The licence details could not be verified.',
      );
    }
    if (response.statusCode == 429 || response.statusCode >= 500) {
      return _result(
        LicenseStatus.serverError,
        errorCode: response.statusCode == 429
            ? 'licence_rate_limited'
            : 'licence_server_error',
      );
    }
    if (response.statusCode != 200 &&
        response.statusCode != 403 &&
        response.statusCode != 409) {
      return _result(
        LicenseStatus.serverError,
        errorCode: 'licence_protocol_error',
      );
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, Object?>) {
        throw const LicenseProtocolException('malformed_signed_envelope');
      }
      final envelope = SignedLicenseEnvelope.fromJson(decoded);
      final entitlement = _verifier.verify(
        envelope: envelope,
        expectedDeviceIdentifier: deviceIdentifier,
        expectedNonce: nonce,
      );
      final record = LicenseRecord(
        licenseIdentifier: entitlement.licenseIdentifier,
        status: entitlement.status,
        registeredDeviceIdentifier: entitlement.deviceIdentifier,
        registeredMobileNumber: previous?.registeredMobileNumber ?? '',
        activationDate: previous?.activationDate ?? entitlement.issuedAt,
        lastValidationDate: entitlement.serverValidatedAt,
        errorCode: entitlement.status == LicenseStatus.active
            ? null
            : _errorCode(entitlement.status),
        signedPayload: envelope.payload,
        signedSignature: envelope.signature,
        signingKeyId: envelope.keyId,
        offlineValidUntil: entitlement.offlineValidUntil,
        lastTrustedServerTime: entitlement.serverValidatedAt,
        lastAcceptedLocalTime: now,
        tokenVersion: entitlement.tokenVersion,
        minimumSupportedAppVersion: entitlement.minimumAppVersion,
        tokenId: entitlement.tokenId,
      );
      return LicenseValidationResult(
        status: entitlement.status,
        checkedAt: now,
        record: record,
        message: _message(entitlement.status),
        errorCode: record.errorCode,
      );
    } on LicenseProtocolException catch (error) {
      return _result(
        LicenseStatus.invalid,
        errorCode: error.code,
        message: 'The licence response could not be verified.',
      );
    } on Object {
      return _result(
        LicenseStatus.invalid,
        errorCode: 'licence_protocol_error',
        message: 'The licence response could not be verified.',
      );
    }
  }

  LicenseValidationResult _offlineFallback(
    LicenseRecord cached,
    String deviceIdentifier,
  ) {
    final now = _clock().toUtc();
    if (_isAuthoritativelyRestricted(cached.status)) {
      final errorCode = cached.errorCode ?? _errorCode(cached.status);
      return LicenseValidationResult(
        status: cached.status,
        checkedAt: now,
        record: cached,
        message: _message(cached.status),
        errorCode: errorCode,
      );
    }
    if (!cached.hasSignedEntitlement) {
      return _result(
        LicenseStatus.networkUnavailable,
        errorCode: 'online_licence_check_required',
        message: 'An online licence check is required.',
      );
    }
    try {
      final entitlement = _verifier.verify(
        envelope: SignedLicenseEnvelope(
          payload: cached.signedPayload!,
          signature: cached.signedSignature!,
          keyId: cached.signingKeyId!,
        ),
        expectedDeviceIdentifier: deviceIdentifier,
      );
      if (entitlement.status != LicenseStatus.active) {
        return LicenseValidationResult(
          status: entitlement.status,
          checkedAt: now,
          record: cached.copyWith(
            status: entitlement.status,
            errorCode: _errorCode(entitlement.status),
          ),
          message: _message(entitlement.status),
          errorCode: _errorCode(entitlement.status),
        );
      }
      final lastLocal = cached.lastAcceptedLocalTime;
      final trustedServer = cached.lastTrustedServerTime;
      if ((lastLocal != null &&
              now.add(backwardClockTolerance).isBefore(lastLocal)) ||
          (trustedServer != null &&
              now.add(backwardClockTolerance).isBefore(trustedServer))) {
        return _result(
          LicenseStatus.networkUnavailable,
          errorCode: 'local_time_validation_required',
          message:
              'The local time could not be validated. Connect to the internet '
              'and check the licence again.',
        );
      }
      if (now.isAfter(entitlement.offlineValidUntil)) {
        return _result(
          LicenseStatus.networkUnavailable,
          errorCode: 'offline_grace_expired',
          message:
              'The seven-day offline allowance has ended. An online licence '
              'check is required.',
        );
      }
      final acceptedLocal = lastLocal != null && lastLocal.isAfter(now)
          ? lastLocal
          : now;
      return LicenseValidationResult(
        status: LicenseStatus.active,
        checkedAt: now,
        record: cached.copyWith(
          status: LicenseStatus.active,
          lastAcceptedLocalTime: acceptedLocal,
          errorCode: null,
        ),
        message:
            'Licence validated from the signed offline allowance. Connect '
            'within seven days of the last online check.',
        usedOfflineGrace: true,
      );
    } on LicenseProtocolException catch (error) {
      return _result(
        LicenseStatus.invalid,
        errorCode: error.code,
        message: 'The stored licence entitlement could not be verified.',
      );
    }
  }

  LicenseValidationResult _configurationFailure() => _result(
    LicenseStatus.serverError,
    errorCode:
        configuration.validationError ?? 'license_service_not_configured',
    message:
        'Release licence validation is not configured correctly. Contact '
        'support before distribution.',
  );

  LicenseValidationResult _result(
    LicenseStatus status, {
    String? errorCode,
    String? message,
  }) {
    return LicenseValidationResult(
      status: status,
      checkedAt: _clock().toUtc(),
      errorCode: errorCode,
      message: message ?? _message(status),
    );
  }

  String _nonce() => base64Url.encode(_randomBytes(24)).replaceAll('=', '');

  static Uint8List _secureRandomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  static String? _normalizeActivationCode(String input) {
    final compact = input.trim().toUpperCase().replaceAll(RegExp(r'[ -]'), '');
    if (!RegExp(r'^SPBL[A-HJ-NP-Z2-9]{20}$').hasMatch(compact)) return null;
    return 'SPBL-${compact.substring(4, 9)}-${compact.substring(9, 14)}-'
        '${compact.substring(14, 19)}-${compact.substring(19, 24)}';
  }

  static String? _message(LicenseStatus status) => switch (status) {
    LicenseStatus.active => null,
    LicenseStatus.suspended =>
      'This lifetime licence is temporarily suspended. Contact support.',
    LicenseStatus.revoked =>
      'This lifetime licence is no longer active. Contact support.',
    LicenseStatus.deviceMismatch =>
      'This licence is registered to a different computer.',
    LicenseStatus.networkUnavailable =>
      'An online licence check is required. Your local data is unchanged.',
    LicenseStatus.invalid => 'The licence could not be verified.',
    LicenseStatus.serverError =>
      'The licence service could not complete validation.',
    LicenseStatus.notActivated => 'This computer is not activated.',
  };

  static String _errorCode(LicenseStatus status) => switch (status) {
    LicenseStatus.suspended => 'licence_suspended',
    LicenseStatus.revoked => 'licence_revoked',
    LicenseStatus.deviceMismatch => 'device_mismatch',
    LicenseStatus.invalid => 'invalid_licence',
    _ => 'licence_validation_failed',
  };

  static bool _isAuthoritativelyRestricted(LicenseStatus status) =>
      status == LicenseStatus.invalid ||
      status == LicenseStatus.suspended ||
      status == LicenseStatus.revoked ||
      status == LicenseStatus.deviceMismatch;
}
