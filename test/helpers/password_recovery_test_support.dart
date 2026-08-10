import 'dart:convert';
import 'dart:typed_data';

import 'package:dreamt_billing/features/authentication/domain/password_recovery_models.dart';
import 'package:dreamt_billing/features/licensing/data/license_client_configuration.dart';
import 'package:dreamt_billing/features/licensing/data/license_http_transport.dart';
import 'package:pointycastle/export.dart';

const recoveryTestDevice =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
const recoveryTestLicence = 'SPBL-TEST-LICENCE';
const recoveryTestKeyId = 'recovery-test-key';

class RecoveryTestSigner {
  RecoveryTestSigner({BigInt? privateValue})
    : domain = ECDomainParameters('prime256v1'),
      privateKey = ECPrivateKey(
        privateValue ?? BigInt.one,
        ECDomainParameters('prime256v1'),
      );

  final ECDomainParameters domain;
  final ECPrivateKey privateKey;

  Map<String, Object?> get publicJwk {
    final point = privateKey.parameters!.G * privateKey.d!;
    return {
      'kty': 'EC',
      'crv': 'P-256',
      'alg': 'ES256',
      'use': 'sig',
      'kid': recoveryTestKeyId,
      'x': _base64(_integerBytes(point!.x!.toBigInteger()!, 32)),
      'y': _base64(_integerBytes(point.y!.toBigInteger()!, 32)),
    };
  }

  Map<String, Object?> claims(
    PasswordRecoveryChallenge challenge,
    DateTime issuedAt, {
    Map<String, Object?> overrides = const {},
  }) => {
    'alg': 'ES256',
    'typ': 'speedybill-password-recovery-grant-v1',
    'grant_id': 'recovery_grant_${'g' * 24}',
    'recovery_request_id': challenge.recoveryRequestId,
    'product_id': 'speedybill',
    'licence_id': challenge.licenceIdentifier,
    'device_hash': recoveryTestDevice,
    'username_binding': challenge.usernameBinding,
    'request_nonce': challenge.requestNonce,
    'licence_token_version': challenge.licenceTokenVersion,
    'issued_at': issuedAt.toUtc().toIso8601String(),
    'expires_at': issuedAt
        .toUtc()
        .add(const Duration(seconds: 60))
        .toIso8601String(),
    'one_time': true,
    'signing_key_id': recoveryTestKeyId,
    'critical': const [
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
    ],
    ...overrides,
  };

  Map<String, Object?> envelope(Map<String, Object?> claims) {
    final payload = Uint8List.fromList(utf8.encode(jsonEncode(claims)));
    final signer = Signer('SHA-256/DET-ECDSA') as ECDSASigner
      ..init(true, PrivateKeyParameter<ECPrivateKey>(privateKey));
    final signature = signer.generateSignature(payload) as ECSignature;
    return {
      'payload': _base64(payload),
      'signature': _base64(
        Uint8List.fromList([
          ..._integerBytes(signature.r, 32),
          ..._integerBytes(signature.s, 32),
        ]),
      ),
      'key_id': recoveryTestKeyId,
    };
  }

  static Uint8List _integerBytes(BigInt value, int length) {
    final result = Uint8List(length);
    var current = value;
    for (var index = length - 1; index >= 0; index--) {
      result[index] = (current & BigInt.from(255)).toInt();
      current >>= 8;
    }
    return result;
  }

  static String _base64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}

LicenseClientConfiguration recoveryTestConfiguration(
  RecoveryTestSigner signer,
) => LicenseClientConfiguration(
  apiBaseUri: Uri.parse('https://recovery.example.test'),
  productId: 'speedybill',
  publicKeysById: {recoveryTestKeyId: signer.publicJwk},
  primaryKeyId: recoveryTestKeyId,
  applicationVersion: '1.0.0+1',
);

class RecoveryTestTransport implements LicenseHttpTransport {
  RecoveryTestTransport(this.handler);
  RecoveryTestTransport.offline()
    : handler = ((_, _) => throw const LicenseNetworkException());

  final LicenseHttpResponse Function(Map<String, Object?> body, Uri uri)
  handler;
  final List<Map<String, Object?>> bodies = [];
  final List<Uri> uris = [];

  @override
  Future<LicenseHttpResponse> post(
    Uri uri,
    Map<String, Object?> body, {
    required Duration timeout,
  }) async {
    bodies.add(Map<String, Object?>.from(body));
    uris.add(uri);
    return handler(body, uri);
  }
}

LicenseHttpResponse recoveryJsonResponse(
  int status,
  Map<String, Object?> body,
) => LicenseHttpResponse(
  statusCode: status,
  body: jsonEncode(body),
  contentType: 'application/json',
);
