import 'dart:convert';

import 'package:dreamt_billing/features/authentication/data/password_recovery_grant_verifier.dart';
import 'package:dreamt_billing/features/authentication/domain/password_recovery_models.dart';
import 'package:dreamt_billing/features/authentication/domain/username_binding.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/password_recovery_test_support.dart';

void main() {
  late RecoveryTestSigner signer;
  late PasswordRecoveryChallenge challenge;
  late DateTime now;
  late PasswordRecoveryGrantVerifier verifier;

  setUp(() {
    signer = RecoveryTestSigner();
    now = DateTime.utc(2026, 8, 9, 10);
    challenge = PasswordRecoveryChallenge(
      recoveryRequestId: 'recovery_${'r' * 24}',
      supportReference: 'RCV-ABCDEFGH',
      userId: 1,
      normalizedUsername: 'owner',
      usernameBinding: PasswordRecoveryUsernameBinding.compute('owner'),
      requestNonce: 'n' * 43,
      licenceIdentifier: recoveryTestLicence,
      licenceTokenVersion: 1,
      applicationVersion: '1.0.0+1',
      requestExpiresAt: now.add(const Duration(hours: 24)),
      createdAt: now.subtract(const Duration(minutes: 1)),
    );
    verifier = PasswordRecoveryGrantVerifier(
      recoveryTestConfiguration(signer),
      clock: () => now,
    );
  });

  test('valid recovery grant is accepted with all expected bindings', () {
    final verified = verifier.verify(
      envelope: _signed(signer, signer.claims(challenge, now)),
      challenge: challenge,
      expectedLicenceIdentifier: recoveryTestLicence,
      expectedDeviceIdentifier: recoveryTestDevice,
      expectedUsernameBinding: challenge.usernameBinding,
    );

    expect(verified.recoveryRequestId, challenge.recoveryRequestId);
    expect(verified.localUserId, challenge.userId);
    expect(verified.normalizedUsername, 'owner');
    expect(verified.licenceTokenVersion, 1);
    expect(verified.expiresAt.difference(verified.issuedAt).inSeconds, 60);
  });

  test('normal licence entitlement and malformed envelopes are rejected', () {
    final normalClaims = <String, Object?>{
      'alg': 'ES256',
      'token_id': 'token_123',
      'licence_id': recoveryTestLicence,
      'product_id': 'speedybill',
      'device_hash': recoveryTestDevice,
      'status': 'active',
      'issued_at': now.toIso8601String(),
      'server_validated_at': now.toIso8601String(),
      'offline_valid_until': now.add(const Duration(days: 7)).toIso8601String(),
      'minimum_app_version': '1.0.0',
      'token_version': 1,
      'request_nonce': challenge.requestNonce,
      'signing_key_id': recoveryTestKeyId,
      'critical': const <String>[],
    };
    expect(
      () => _verify(verifier, challenge, _signed(signer, normalClaims)),
      throwsA(isA<RecoveryGrantProtocolException>()),
    );
    expect(
      () => SignedRecoveryEnvelope.fromJson(const {'payload': 'abc'}),
      throwsA(isA<RecoveryGrantProtocolException>()),
    );
    expect(
      () => SignedRecoveryEnvelope.fromJson(const {
        'payload': 'abc',
        'signature': '',
        'key_id': recoveryTestKeyId,
      }),
      throwsA(isA<RecoveryGrantProtocolException>()),
    );
  });

  test('signature, key, purpose and critical-claim failures are rejected', () {
    final validEnvelope = signer.envelope(signer.claims(challenge, now));
    final signature = validEnvelope['signature']! as String;
    final tampered = Map<String, Object?>.from(validEnvelope)
      ..['signature'] =
          '${signature.substring(0, signature.length - 1)}'
          '${signature.endsWith('A') ? 'B' : 'A'}';
    final wrongKey = Map<String, Object?>.from(validEnvelope)
      ..['key_id'] = 'wrong-key';
    final cases = <Map<String, Object?>>[
      tampered,
      wrongKey,
      signer.envelope(
        signer.claims(
          challenge,
          now,
          overrides: {'typ': 'licence-entitlement'},
        ),
      ),
      signer.envelope(
        signer.claims(
          challenge,
          now,
          overrides: {
            'critical': [
              ...signer.claims(challenge, now)['critical']! as List<Object?>,
              'unknown_claim',
            ],
          },
        ),
      ),
    ];
    for (final envelope in cases) {
      expect(
        () => _verify(
          verifier,
          challenge,
          SignedRecoveryEnvelope.fromJson(envelope),
        ),
        throwsA(isA<RecoveryGrantProtocolException>()),
      );
    }
  });

  test('expired and every continuity mismatch are rejected', () {
    final claimOverrides = <Map<String, Object?>>[
      {
        'issued_at': now.subtract(const Duration(minutes: 2)).toIso8601String(),
        'expires_at': now
            .subtract(const Duration(minutes: 1))
            .toIso8601String(),
      },
      {'product_id': 'other_product'},
      {'licence_id': 'SPBL-OTHER-LICENCE'},
      {'device_hash': 'b' * 64},
      {'username_binding': 'u' * 43},
      {'recovery_request_id': 'recovery_${'x' * 24}'},
      {'request_nonce': 'q' * 43},
      {'licence_token_version': 2},
      {'one_time': false},
      {'signing_key_id': 'wrong-key'},
    ];
    for (final overrides in claimOverrides) {
      final envelope = _signed(
        signer,
        signer.claims(challenge, now, overrides: overrides),
      );
      expect(
        () => _verify(verifier, challenge, envelope),
        throwsA(isA<RecoveryGrantProtocolException>()),
        reason: jsonEncode(overrides),
      );
    }
  });
}

SignedRecoveryEnvelope _signed(
  RecoveryTestSigner signer,
  Map<String, Object?> claims,
) => SignedRecoveryEnvelope.fromJson(signer.envelope(claims));

VerifiedRecoveryGrant _verify(
  PasswordRecoveryGrantVerifier verifier,
  PasswordRecoveryChallenge challenge,
  SignedRecoveryEnvelope envelope,
) => verifier.verify(
  envelope: envelope,
  challenge: challenge,
  expectedLicenceIdentifier: recoveryTestLicence,
  expectedDeviceIdentifier: recoveryTestDevice,
  expectedUsernameBinding: challenge.usernameBinding,
);
