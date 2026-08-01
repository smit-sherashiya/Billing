import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../domain/license_models.dart';
import 'license_client_configuration.dart';

class SignedLicenseEnvelope {
  const SignedLicenseEnvelope({
    required this.payload,
    required this.signature,
    required this.keyId,
  });

  final String payload;
  final String signature;
  final String keyId;

  factory SignedLicenseEnvelope.fromJson(Map<String, Object?> json) {
    final payload = json['payload'];
    final signature = json['signature'];
    final keyId = json['key_id'];
    if (payload is! String ||
        signature is! String ||
        keyId is! String ||
        payload.isEmpty ||
        signature.isEmpty ||
        keyId.isEmpty ||
        json.length != 3) {
      throw const LicenseProtocolException('malformed_signed_envelope');
    }
    return SignedLicenseEnvelope(
      payload: payload,
      signature: signature,
      keyId: keyId,
    );
  }
}

class VerifiedLicenseEntitlement {
  const VerifiedLicenseEntitlement({
    required this.envelope,
    required this.tokenId,
    required this.licenseIdentifier,
    required this.productId,
    required this.deviceIdentifier,
    required this.status,
    required this.issuedAt,
    required this.serverValidatedAt,
    required this.offlineValidUntil,
    required this.minimumAppVersion,
    required this.tokenVersion,
    required this.requestNonce,
  });

  final SignedLicenseEnvelope envelope;
  final String tokenId;
  final String licenseIdentifier;
  final String productId;
  final String deviceIdentifier;
  final LicenseStatus status;
  final DateTime issuedAt;
  final DateTime serverValidatedAt;
  final DateTime offlineValidUntil;
  final String minimumAppVersion;
  final int tokenVersion;
  final String requestNonce;
}

class LicenseProtocolException implements Exception {
  const LicenseProtocolException(this.code);

  final String code;
}

class SignedEntitlementVerifier {
  SignedEntitlementVerifier(this.configuration);

  static const _supportedCriticalClaims = <String>{
    'alg',
    'product_id',
    'device_hash',
    'status',
    'offline_valid_until',
    'token_version',
    'request_nonce',
    'signing_key_id',
  };

  final LicenseClientConfiguration configuration;

  VerifiedLicenseEntitlement verify({
    required SignedLicenseEnvelope envelope,
    required String expectedDeviceIdentifier,
    String? expectedNonce,
  }) {
    final keyJson = configuration.publicKeysById[envelope.keyId];
    if (keyJson == null) {
      throw const LicenseProtocolException('unknown_signing_key');
    }
    final payloadBytes = _decodeBase64Url(envelope.payload);
    final signatureBytes = _decodeBase64Url(envelope.signature);
    if (!_verifySignature(payloadBytes, signatureBytes, keyJson)) {
      throw const LicenseProtocolException('invalid_entitlement_signature');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(payloadBytes, allowMalformed: false));
    } on Object {
      throw const LicenseProtocolException('invalid_entitlement_payload');
    }
    if (decoded is! Map<String, Object?>) {
      throw const LicenseProtocolException('invalid_entitlement_payload');
    }
    final alg = _string(decoded, 'alg');
    final tokenId = _string(decoded, 'token_id');
    final licenseId = _string(decoded, 'licence_id');
    final productId = _string(decoded, 'product_id');
    final deviceHash = _string(decoded, 'device_hash');
    final statusName = _string(decoded, 'status');
    final issuedAt = _utcDate(decoded, 'issued_at');
    final validatedAt = _utcDate(decoded, 'server_validated_at');
    final offlineUntil = _utcDate(decoded, 'offline_valid_until');
    final minimumVersion = _string(decoded, 'minimum_app_version');
    final tokenVersion = decoded['token_version'];
    final nonce = _string(decoded, 'request_nonce');
    final signingKeyId = _string(decoded, 'signing_key_id');
    final critical = decoded['critical'];

    if (alg != 'ES256') {
      throw const LicenseProtocolException('unsupported_entitlement_algorithm');
    }
    if (signingKeyId != envelope.keyId ||
        productId != configuration.productId ||
        deviceHash != expectedDeviceIdentifier ||
        (expectedNonce != null && nonce != expectedNonce)) {
      throw const LicenseProtocolException('entitlement_claim_mismatch');
    }
    if (critical is! List ||
        critical.any(
          (claim) =>
              claim is! String || !_supportedCriticalClaims.contains(claim),
        ) ||
        !_supportedCriticalClaims.every(critical.contains)) {
      throw const LicenseProtocolException('unknown_critical_claim');
    }
    if (tokenVersion is! int || tokenVersion <= 0) {
      throw const LicenseProtocolException('invalid_token_version');
    }
    if (_compareVersions(configuration.applicationVersion, minimumVersion) <
        0) {
      throw const LicenseProtocolException('minimum_app_version_required');
    }
    if (issuedAt.isAfter(validatedAt.add(const Duration(minutes: 5))) ||
        offlineUntil.isBefore(validatedAt)) {
      throw const LicenseProtocolException('invalid_entitlement_time');
    }
    final status = switch (statusName) {
      'active' => LicenseStatus.active,
      'suspended' => LicenseStatus.suspended,
      'revoked' => LicenseStatus.revoked,
      'device_mismatch' => LicenseStatus.deviceMismatch,
      'invalid' => LicenseStatus.invalid,
      _ => throw const LicenseProtocolException('unknown_licence_status'),
    };
    return VerifiedLicenseEntitlement(
      envelope: envelope,
      tokenId: tokenId,
      licenseIdentifier: licenseId,
      productId: productId,
      deviceIdentifier: deviceHash,
      status: status,
      issuedAt: issuedAt,
      serverValidatedAt: validatedAt,
      offlineValidUntil: offlineUntil,
      minimumAppVersion: minimumVersion,
      tokenVersion: tokenVersion,
      requestNonce: nonce,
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
      throw const LicenseProtocolException('invalid_base64url');
    }
    try {
      return base64Url.decode(base64Url.normalize(source));
    } on Object {
      throw const LicenseProtocolException('invalid_base64url');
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
      throw const LicenseProtocolException('missing_entitlement_claim');
    }
    return value;
  }

  static DateTime _utcDate(Map<String, Object?> map, String key) {
    final source = _string(map, key);
    if (!source.endsWith('Z')) {
      throw const LicenseProtocolException('invalid_entitlement_time');
    }
    final value = DateTime.tryParse(source);
    if (value == null || !value.isUtc) {
      throw const LicenseProtocolException('invalid_entitlement_time');
    }
    return value;
  }

  static int _compareVersions(String left, String right) {
    List<int>? parts(String value) {
      final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(value);
      if (match == null) return null;
      return [
        for (var index = 1; index <= 3; index++) int.parse(match[index]!),
      ];
    }

    final a = parts(left);
    final b = parts(right);
    if (a == null || b == null) {
      throw const LicenseProtocolException('invalid_application_version');
    }
    for (var index = 0; index < 3; index++) {
      final comparison = a[index].compareTo(b[index]);
      if (comparison != 0) return comparison;
    }
    return 0;
  }
}
