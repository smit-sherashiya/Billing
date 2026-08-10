import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../../core/security/password_hasher.dart';
import '../../../core/services/device_identity_service.dart';
import '../../licensing/data/license_client_configuration.dart';
import '../../licensing/data/license_http_transport.dart';
import '../../licensing/domain/license_models.dart';
import '../../licensing/domain/license_repository.dart';
import '../domain/password_policy.dart';
import '../domain/password_recovery_models.dart';
import '../domain/password_recovery_service.dart';
import '../domain/username_binding.dart';
import 'drift_password_recovery_repository.dart';
import 'password_recovery_grant_verifier.dart';

class HttpPasswordRecoveryService implements PasswordRecoveryService {
  HttpPasswordRecoveryService({
    required this.configuration,
    required LicenseRepository licenseRepository,
    required DeviceIdentityService deviceIdentityService,
    required DriftPasswordRecoveryRepository recoveryRepository,
    required PasswordHasher passwordHasher,
    LicenseHttpTransport? transport,
    PasswordRecoveryGrantVerifier? grantVerifier,
    DateTime Function()? clock,
    Uint8List Function(int)? randomBytes,
    this.requestTimeout = const Duration(seconds: 8),
  }) : _licenseRepository = licenseRepository,
       _deviceIdentityService = deviceIdentityService,
       _recoveryRepository = recoveryRepository,
       _passwordHasher = passwordHasher,
       _transport =
           transport ??
           const DartIoLicenseHttpTransport(maximumResponseBytes: 16 * 1024),
       _grantVerifier =
           grantVerifier ??
           PasswordRecoveryGrantVerifier(configuration, clock: clock),
       _clock = clock ?? DateTime.now,
       _randomBytes = randomBytes ?? _secureRandomBytes;

  final LicenseClientConfiguration configuration;
  final LicenseRepository _licenseRepository;
  final DeviceIdentityService _deviceIdentityService;
  final DriftPasswordRecoveryRepository _recoveryRepository;
  final PasswordHasher _passwordHasher;
  final LicenseHttpTransport _transport;
  final PasswordRecoveryGrantVerifier _grantVerifier;
  final DateTime Function() _clock;
  final Uint8List Function(int) _randomBytes;
  final Duration requestTimeout;

  @override
  Future<void> discardLocalChallenge(PasswordRecoveryChallenge challenge) =>
      _recoveryRepository.discardCurrentChallenge(challenge.recoveryRequestId);

  @override
  Future<PasswordRecoveryChallenge> createRequest({
    required String username,
  }) async {
    _requireSecureConfiguration();
    final normalizedUsername = PasswordRecoveryUsernameBinding.normalize(
      username,
    );
    final user = await _recoveryRepository.findActiveUser(normalizedUsername);
    final identity = await _currentInstallationIdentity();
    if (user == null) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    final nonce = _base64Url(_randomBytes(32));
    final binding = PasswordRecoveryUsernameBinding.compute(normalizedUsername);
    final response = await _post(
      '/v1/password-recovery/requests',
      {
        'protocol_version': 1,
        'product_id': configuration.productId,
        'licence_id': identity.record.licenseIdentifier,
        'device_hash': identity.deviceIdentifier,
        'username_binding': binding,
        'application_version': configuration.applicationVersion,
        'request_nonce': nonce,
      },
      networkFailure: PasswordRecoveryFailure.internetRequired,
    );
    if (response.statusCode != 201) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    final body = _jsonObject(response);
    const expectedKeys = {
      'recovery_request_id',
      'support_reference',
      'request_expires_at',
    };
    if (body.keys.toSet().length != expectedKeys.length ||
        !body.keys.toSet().containsAll(expectedKeys) ||
        body['recovery_request_id'] is! String ||
        body['support_reference'] is! String ||
        body['request_expires_at'] is! String) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    final recoveryRequestId = body['recovery_request_id']! as String;
    final supportReference = body['support_reference']! as String;
    final expiresSource = body['request_expires_at']! as String;
    final expiresAt = DateTime.tryParse(expiresSource);
    final createdAt = _clock().toUtc();
    if (!RegExp(
          r'^recovery_[A-Za-z0-9_-]{22,128}$',
        ).hasMatch(recoveryRequestId) ||
        !RegExp(r'^RCV-[A-HJ-NP-Z2-9-]{8,64}$').hasMatch(supportReference) ||
        !expiresSource.endsWith('Z') ||
        expiresAt == null ||
        !expiresAt.isUtc ||
        !expiresAt.isAfter(createdAt) ||
        expiresAt.isAfter(
          createdAt.add(const Duration(hours: 24, minutes: 5)),
        )) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }

    final challenge = PasswordRecoveryChallenge(
      recoveryRequestId: recoveryRequestId,
      supportReference: supportReference,
      userId: user.id,
      normalizedUsername: normalizedUsername,
      usernameBinding: binding,
      requestNonce: nonce,
      licenceIdentifier: identity.record.licenseIdentifier,
      licenceTokenVersion: identity.record.tokenVersion!,
      applicationVersion: configuration.applicationVersion,
      requestExpiresAt: expiresAt,
      createdAt: createdAt,
    );
    try {
      await _recoveryRepository.replaceCurrentChallenge(challenge);
    } on Object {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.newRequestRequired,
      );
    }
    return challenge;
  }

  @override
  Future<void> redeemAndReset({
    required PasswordRecoveryChallenge challenge,
    required String authorizationCode,
    required String newPassword,
    required String confirmedPassword,
  }) async {
    if (!PasswordPolicy.meetsMinimumLength(newPassword)) {
      throw const FormatException(PasswordPolicy.minimumLengthMessage);
    }
    if (newPassword != confirmedPassword) {
      throw const FormatException('Passwords do not match.');
    }
    if (authorizationCode.trim().isEmpty) {
      throw const FormatException('Recovery code is required.');
    }
    _requireSecureConfiguration();
    final stored = await _recoveryRepository.getCurrentChallenge(
      challenge.recoveryRequestId,
    );
    if (stored == null || !_sameChallenge(stored, challenge)) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.newRequestRequired,
      );
    }
    if (!_clock().toUtc().isBefore(stored.requestExpiresAt)) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.requestExpired,
      );
    }
    final identity = await _currentInstallationIdentity();
    if (identity.record.licenseIdentifier != stored.licenceIdentifier ||
        identity.record.tokenVersion != stored.licenceTokenVersion) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.newRequestRequired,
      );
    }
    final user = await _recoveryRepository.findActiveUser(
      stored.normalizedUsername,
    );
    final currentBinding = user == null
        ? ''
        : PasswordRecoveryUsernameBinding.compute(user.username);
    if (user == null ||
        user.id != stored.userId ||
        currentBinding != stored.usernameBinding) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.newRequestRequired,
      );
    }

    // Hash before consuming the server authorization so the local commit can
    // follow immediately after strict grant verification.
    final replacementHash = await _passwordHasher.hash(newPassword);
    final response = await _post(
      '/v1/password-recovery/redeem',
      {
        'protocol_version': 1,
        'recovery_request_id': stored.recoveryRequestId,
        'product_id': configuration.productId,
        'licence_id': identity.record.licenseIdentifier,
        'device_hash': identity.deviceIdentifier,
        'username_binding': currentBinding,
        'request_nonce': stored.requestNonce,
        'application_version': configuration.applicationVersion,
        'authorization_code': authorizationCode.trim(),
      },
      networkFailure: PasswordRecoveryFailure.newRequestRequired,
    );
    if (response.statusCode != 200) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    try {
      final envelope = SignedRecoveryEnvelope.fromJson(_jsonObject(response));
      final grant = _grantVerifier.verify(
        envelope: envelope,
        challenge: stored,
        expectedLicenceIdentifier: identity.record.licenseIdentifier,
        expectedDeviceIdentifier: identity.deviceIdentifier,
        expectedUsernameBinding: currentBinding,
      );
      await _recoveryRepository.applyVerifiedPasswordRecovery(
        grant: grant,
        replacementPasswordHash: replacementHash,
      );
    } on PasswordRecoveryException {
      rethrow;
    } on Object {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.newRequestRequired,
      );
    }
  }

  void _requireSecureConfiguration() {
    final uri = configuration.apiBaseUri;
    if (!configuration.isConfigured || uri == null || uri.scheme != 'https') {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
  }

  Future<_InstallationIdentity> _currentInstallationIdentity() async {
    final record = await _licenseRepository.getCached();
    String deviceIdentifier;
    try {
      deviceIdentifier = await _deviceIdentityService.getDeviceIdentifier();
    } on Object {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    if (record == null ||
        record.status != LicenseStatus.active ||
        record.tokenVersion == null ||
        record.tokenVersion! <= 0 ||
        record.registeredDeviceIdentifier != deviceIdentifier ||
        !RegExp(r'^[A-Z0-9_-]{8,128}$').hasMatch(record.licenseIdentifier) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(deviceIdentifier)) {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    return _InstallationIdentity(record, deviceIdentifier);
  }

  Future<LicenseHttpResponse> _post(
    String path,
    Map<String, Object?> body, {
    required PasswordRecoveryFailure networkFailure,
  }) async {
    try {
      return await _transport.post(
        configuration.endpoint(path),
        body,
        timeout: requestTimeout,
      );
    } on LicenseNetworkException {
      throw PasswordRecoveryException(networkFailure);
    } on Object {
      throw PasswordRecoveryException(networkFailure);
    }
  }

  Map<String, Object?> _jsonObject(LicenseHttpResponse response) {
    if (response.contentType != 'application/json') {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException();
      }
      return decoded;
    } on Object {
      throw const PasswordRecoveryException(
        PasswordRecoveryFailure.verificationFailed,
      );
    }
  }

  static bool _sameChallenge(
    PasswordRecoveryChallenge left,
    PasswordRecoveryChallenge right,
  ) =>
      left.recoveryRequestId == right.recoveryRequestId &&
      left.supportReference == right.supportReference &&
      left.userId == right.userId &&
      left.normalizedUsername == right.normalizedUsername &&
      left.usernameBinding == right.usernameBinding &&
      left.requestNonce == right.requestNonce &&
      left.licenceIdentifier == right.licenceIdentifier &&
      left.licenceTokenVersion == right.licenceTokenVersion &&
      left.applicationVersion == right.applicationVersion &&
      _samePersistedSecond(left.requestExpiresAt, right.requestExpiresAt) &&
      _samePersistedSecond(left.createdAt, right.createdAt);

  static bool _samePersistedSecond(DateTime left, DateTime right) =>
      left.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond ==
      right.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;

  static Uint8List _secureRandomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  static String _base64Url(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}

class _InstallationIdentity {
  const _InstallationIdentity(this.record, this.deviceIdentifier);

  final LicenseRecord record;
  final String deviceIdentifier;
}
