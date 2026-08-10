import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../../licensing/data/license_client_configuration.dart';
import '../domain/password_recovery_models.dart';

class SignedRecoveryEnvelope {
  const SignedRecoveryEnvelope({
    required this.payload,
    required this.signature,
    required this.keyId,
  });

  final String payload;
  final String signature;
  final String keyId;

  factory SignedRecoveryEnvelope.fromJson(Map<String, Object?> json) {
    if (json.length != 3 ||
        json['payload'] is! String ||
        json['signature'] is! String ||
        json['key_id'] is! String ||
        (json['payload']! as String).isEmpty ||
        (json['signature']! as String).isEmpty ||
        (json['key_id']! as String).isEmpty) {
      throw const RecoveryGrantProtocolException('malformed_envelope');
    }
    return SignedRecoveryEnvelope(
      payload: json['payload']! as String,
      signature: json['signature']! as String,
      keyId: json['key_id']! as String,
    );
  }
}

final class VerifiedRecoveryGrant {
  const VerifiedRecoveryGrant._({
    required this.grantId,
    required this.recoveryRequestId,
    required this.productId,
    required this.licenceIdentifier,
    required this.deviceIdentifier,
    required this.usernameBinding,
    required this.normalizedUsername,
    required this.localUserId,
    required this.requestNonce,
    required this.licenceTokenVersion,
    required this.issuedAt,
    required this.expiresAt,
  });

  final String grantId;
  final String recoveryRequestId;
  final String productId;
  final String licenceIdentifier;
  final String deviceIdentifier;
  final String usernameBinding;
  final String normalizedUsername;
  final int localUserId;
  final String requestNonce;
  final int licenceTokenVersion;
  final DateTime issuedAt;
  final DateTime expiresAt;
}

class RecoveryGrantProtocolException implements Exception {
  const RecoveryGrantProtocolException(this.code);

  final String code;
}

class PasswordRecoveryGrantVerifier {
  PasswordRecoveryGrantVerifier(
    this.configuration, {
    DateTime Function()? clock,
    this.clockTolerance = const Duration(seconds: 5),
  }) : _clock = clock ?? DateTime.now;

  static const grantType = 'speedybill-password-recovery-grant-v1';
  static const _claimNames = <String>{
    'alg',
    'typ',
    'grant_id',
    'recovery_request_id',
    'product_id',
    'licence_id',
    'device_hash',
    'username_binding',
    'request_nonce',
    'licence_token_version',
    'issued_at',
    'expires_at',
    'one_time',
    'signing_key_id',
    'critical',
  };
  static const _criticalClaims = <String>{
    'typ',
    'product_id',
    'licence_id',
    'device_hash',
    'username_binding',
    'request_nonce',
    'licence_token_version',
    'expires_at',
    'one_time',
    'signing_key_id',
  };

  final LicenseClientConfiguration configuration;
  final DateTime Function() _clock;
  final Duration clockTolerance;

  VerifiedRecoveryGrant verify({
    required SignedRecoveryEnvelope envelope,
    required PasswordRecoveryChallenge challenge,
    required String expectedLicenceIdentifier,
    required String expectedDeviceIdentifier,
    required String expectedUsernameBinding,
  }) {
    if (envelope.keyId != configuration.primaryKeyId) {
      throw const RecoveryGrantProtocolException('wrong_signing_key');
    }
    final key = configuration.publicKeysById[envelope.keyId];
    if (key == null) {
      throw const RecoveryGrantProtocolException('wrong_signing_key');
    }
    final payloadBytes = _decodeBase64Url(envelope.payload);
    final signatureBytes = _decodeBase64Url(envelope.signature);
    if (!_verifySignature(payloadBytes, signatureBytes, key)) {
      throw const RecoveryGrantProtocolException('invalid_signature');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(payloadBytes, allowMalformed: false));
    } on Object {
      throw const RecoveryGrantProtocolException('invalid_payload');
    }
    if (decoded is! Map<String, Object?> ||
        decoded.keys.toSet().length != _claimNames.length ||
        !decoded.keys.toSet().containsAll(_claimNames)) {
      throw const RecoveryGrantProtocolException('invalid_claim_shape');
    }

    final critical = decoded['critical'];
    if (critical is! List ||
        critical.length != _criticalClaims.length ||
        critical.any((claim) => claim is! String) ||
        critical.toSet().length != _criticalClaims.length ||
        !critical.toSet().containsAll(_criticalClaims)) {
      throw const RecoveryGrantProtocolException('unknown_critical_claim');
    }

    final issuedAt = _utcDate(decoded, 'issued_at');
    final expiresAt = _utcDate(decoded, 'expires_at');
    final now = _clock().toUtc();
    if (decoded['alg'] != 'ES256' ||
        decoded['typ'] != grantType ||
        decoded['one_time'] != true ||
        decoded['product_id'] != configuration.productId ||
        decoded['licence_id'] != expectedLicenceIdentifier ||
        decoded['device_hash'] != expectedDeviceIdentifier ||
        decoded['username_binding'] != expectedUsernameBinding ||
        decoded['recovery_request_id'] != challenge.recoveryRequestId ||
        decoded['request_nonce'] != challenge.requestNonce ||
        decoded['licence_token_version'] != challenge.licenceTokenVersion ||
        decoded['signing_key_id'] != envelope.keyId) {
      throw const RecoveryGrantProtocolException('claim_mismatch');
    }
    if (issuedAt.isAfter(now.add(clockTolerance)) ||
        issuedAt.isBefore(challenge.createdAt.subtract(clockTolerance)) ||
        expiresAt.difference(issuedAt) != const Duration(seconds: 60) ||
        !expiresAt.isAfter(now.subtract(clockTolerance))) {
      throw const RecoveryGrantProtocolException('invalid_grant_time');
    }

    final grantId = _string(decoded, 'grant_id');
    final recoveryRequestId = _string(decoded, 'recovery_request_id');
    final licenceIdentifier = _string(decoded, 'licence_id');
    final deviceIdentifier = _string(decoded, 'device_hash');
    final usernameBinding = _string(decoded, 'username_binding');
    final requestNonce = _string(decoded, 'request_nonce');
    final tokenVersion = decoded['licence_token_version'];
    if (!RegExp(r'^recovery_grant_[A-Za-z0-9_-]{22,128}$').hasMatch(grantId) ||
        !RegExp(
          r'^recovery_[A-Za-z0-9_-]{22,128}$',
        ).hasMatch(recoveryRequestId) ||
        !RegExp(r'^[A-Z0-9_-]{8,128}$').hasMatch(licenceIdentifier) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(deviceIdentifier) ||
        !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(usernameBinding) ||
        !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(requestNonce) ||
        tokenVersion is! int ||
        tokenVersion <= 0) {
      throw const RecoveryGrantProtocolException('invalid_claim_value');
    }

    return VerifiedRecoveryGrant._(
      grantId: grantId,
      recoveryRequestId: recoveryRequestId,
      productId: configuration.productId,
      licenceIdentifier: licenceIdentifier,
      deviceIdentifier: deviceIdentifier,
      usernameBinding: usernameBinding,
      normalizedUsername: challenge.normalizedUsername,
      localUserId: challenge.userId,
      requestNonce: requestNonce,
      licenceTokenVersion: tokenVersion,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
    );
  }

  bool _verifySignature(
    Uint8List payload,
    Uint8List signature,
    Map<String, Object?> jwk,
  ) {
    if (signature.length != 64) return false;
    try {
      final domain = ECDomainParameters('prime256v1');
      final x = _bigInt(_decodeBase64Url(jwk['x']! as String));
      final y = _bigInt(_decodeBase64Url(jwk['y']! as String));
      final publicKey = ECPublicKey(domain.curve.createPoint(x, y), domain);
      final verifier = ECDSASigner(SHA256Digest())
        ..init(false, PublicKeyParameter<ECPublicKey>(publicKey));
      return verifier.verifySignature(
        payload,
        ECSignature(
          _bigInt(Uint8List.sublistView(signature, 0, 32)),
          _bigInt(Uint8List.sublistView(signature, 32, 64)),
        ),
      );
    } on Object {
      return false;
    }
  }

  static Uint8List _decodeBase64Url(String source) {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(source)) {
      throw const RecoveryGrantProtocolException('invalid_base64url');
    }
    try {
      return base64Url.decode(base64Url.normalize(source));
    } on Object {
      throw const RecoveryGrantProtocolException('invalid_base64url');
    }
  }

  static BigInt _bigInt(Uint8List bytes) {
    var value = BigInt.zero;
    for (final byte in bytes) {
      value = (value << 8) | BigInt.from(byte);
    }
    return value;
  }

  static String _string(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is! String || value.isEmpty) {
      throw const RecoveryGrantProtocolException('missing_claim');
    }
    return value;
  }

  static DateTime _utcDate(Map<String, Object?> map, String key) {
    final value = _string(map, key);
    final parsed = DateTime.tryParse(value);
    if (!value.endsWith('Z') || parsed == null || !parsed.isUtc) {
      throw const RecoveryGrantProtocolException('invalid_grant_time');
    }
    return parsed;
  }
}
