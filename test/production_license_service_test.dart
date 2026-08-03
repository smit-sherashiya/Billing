import 'dart:convert';
import 'dart:typed_data';

import 'package:dreamt_billing/features/licensing/data/http_license_service.dart';
import 'package:dreamt_billing/features/licensing/data/license_client_configuration.dart';
import 'package:dreamt_billing/features/licensing/data/license_http_transport.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';

void main() {
  late _EntitlementSigner signer;
  late LicenseClientConfiguration configuration;
  final validationTime = DateTime.utc(2026, 8, 1, 10);
  const device =
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

  setUpAll(() {
    signer = _EntitlementSigner();
    configuration = LicenseClientConfiguration(
      apiBaseUri: Uri.parse('https://licence.example.test'),
      productId: 'speedybill',
      publicKeysById: {'test-key': signer.publicJwk},
      primaryKeyId: 'test-key',
      applicationVersion: '0.6.2+1',
    );
  });

  test(
    'production configuration fails closed for missing or unsafe values',
    () {
      expect(
        LicenseClientConfiguration.fromEnvironment().isConfigured,
        isFalse,
      );
      final missing = LicenseClientConfiguration(
        apiBaseUri: null,
        productId: '',
        publicKeysById: const {},
        primaryKeyId: '',
        applicationVersion: '0.6.2+1',
      );
      expect(missing.isConfigured, isFalse);
      final http = LicenseClientConfiguration(
        apiBaseUri: Uri.parse('http://licence.example.test'),
        productId: 'speedybill',
        publicKeysById: {'test-key': signer.publicJwk},
        primaryKeyId: 'test-key',
        applicationVersion: '0.6.2+1',
      );
      expect(http.isConfigured, isFalse);
      final privateKey = Map<String, Object?>.from(signer.publicJwk)
        ..['d'] = 'not-allowed';
      expect(
        LicenseClientConfiguration(
          apiBaseUri: Uri.parse('https://licence.example.test'),
          productId: 'speedybill',
          publicKeysById: {'test-key': privateKey},
          primaryKeyId: 'test-key',
          applicationVersion: '0.6.2+1',
        ).isConfigured,
        isFalse,
      );
    },
  );

  test(
    'online activation verifies signed response and stores entitlement',
    () async {
      final transport = _FakeTransport((body, _) {
        expect(body.keys, {
          'activation_code',
          'product_id',
          'device_hash',
          'application_version',
          'request_nonce',
        });
        return _signedResponse(
          signer,
          body: body,
          status: 'active',
          validationTime: validationTime,
        );
      });
      final service = _service(configuration, transport, validationTime);
      final result = await service.activate(
        activationCode: 'spbl abcde fghjk mnpqr stuvw',
        deviceIdentifier: device,
      );

      expect(result.status, LicenseStatus.active);
      expect(result.record?.licenseIdentifier, 'SPBL-TEST-LICENCE');
      expect(result.record?.hasSignedEntitlement, isTrue);
      expect(
        result.record?.offlineValidUntil,
        validationTime.add(const Duration(days: 7)),
      );
      expect(transport.lastBody?.containsKey('party'), isFalse);
      expect(transport.lastBody?.containsKey('business_profile'), isFalse);
    },
  );

  test('online startup validation refreshes the signed entitlement', () async {
    final cached = signer.record(
      device: device,
      validatedAt: validationTime.subtract(const Duration(days: 1)),
    );
    final transport = _FakeTransport(
      (body, _) => _signedResponse(
        signer,
        body: body,
        status: 'active',
        validationTime: validationTime,
      ),
    );
    final result = await _service(
      configuration,
      transport,
      validationTime,
    ).validate(cachedRecord: cached, deviceIdentifier: device);

    expect(result.status, LicenseStatus.active);
    expect(result.usedOfflineGrace, isFalse);
    expect(result.record?.lastTrustedServerTime, validationTime);
  });

  test(
    'valid offline grace and exact deadline boundary allow local login',
    () async {
      for (final now in [
        validationTime.add(const Duration(days: 6, hours: 23)),
        validationTime.add(const Duration(days: 7)),
      ]) {
        final cached = signer.record(
          device: device,
          validatedAt: validationTime,
        );
        final transport = _FakeTransport.networkFailure();
        final result = await _service(
          configuration,
          transport,
          now,
        ).validate(cachedRecord: cached, deviceIdentifier: device);
        expect(result.status, LicenseStatus.active);
        expect(result.usedOfflineGrace, isTrue);
        expect(transport.calls, 3);
      }
    },
  );

  test('expired grace requires an online licence check', () async {
    final result =
        await _service(
          configuration,
          _FakeTransport.networkFailure(),
          validationTime.add(const Duration(days: 7, milliseconds: 1)),
        ).validate(
          cachedRecord: signer.record(
            device: device,
            validatedAt: validationTime,
          ),
          deviceIdentifier: device,
        );
    expect(result.status, LicenseStatus.networkUnavailable);
    expect(result.errorCode, 'offline_grace_expired');
  });

  test(
    'authoritative invalid response never uses cached offline grace',
    () async {
      final onlineResult =
          await _service(
            configuration,
            _FakeTransport(
              (_, _) => const LicenseHttpResponse(
                statusCode: 404,
                body: '{"error":"invalid_licence"}',
                contentType: 'application/json',
              ),
            ),
            validationTime,
          ).validate(
            cachedRecord: signer.record(
              device: device,
              validatedAt: validationTime.subtract(const Duration(days: 1)),
            ),
            deviceIdentifier: device,
          );

      expect(onlineResult.status, LicenseStatus.invalid);
      expect(onlineResult.errorCode, 'invalid_licence');
      expect(onlineResult.record?.status, LicenseStatus.invalid);
      expect(onlineResult.usedOfflineGrace, isFalse);

      final offlineResult = await _service(
        configuration,
        _FakeTransport.networkFailure(),
        validationTime.add(const Duration(hours: 1)),
      ).validate(cachedRecord: onlineResult.record!, deviceIdentifier: device);

      expect(offlineResult.status, LicenseStatus.invalid);
      expect(offlineResult.errorCode, 'invalid_licence');
      expect(offlineResult.usedOfflineGrace, isFalse);
    },
  );

  test(
    'verified revoked and suspended responses override cached grace',
    () async {
      for (final entry in {
        'revoked': LicenseStatus.revoked,
        'suspended': LicenseStatus.suspended,
      }.entries) {
        final transport = _FakeTransport(
          (body, _) => _signedResponse(
            signer,
            body: body,
            status: entry.key,
            validationTime: validationTime,
          ),
        );
        final result = await _service(configuration, transport, validationTime)
            .validate(
              cachedRecord: signer.record(
                device: device,
                validatedAt: validationTime.subtract(const Duration(days: 1)),
              ),
              deviceIdentifier: device,
            );
        expect(result.status, entry.value);
        expect(result.usedOfflineGrace, isFalse);
      }
    },
  );

  test('device mismatch restricts immediately', () async {
    final transport = _FakeTransport(
      (body, _) => _signedResponse(
        signer,
        body: body,
        status: 'device_mismatch',
        validationTime: validationTime,
      ),
    );
    final result = await _service(configuration, transport, validationTime)
        .validate(
          cachedRecord: signer.record(
            device: device,
            validatedAt: validationTime,
          ),
          deviceIdentifier: device,
        );
    expect(result.status, LicenseStatus.deviceMismatch);
    expect(result.usedOfflineGrace, isFalse);
  });

  test(
    'modified signature, unknown key, wrong product and device are rejected',
    () async {
      final cases = <LicenseHttpResponse Function(Map<String, Object?>)>[
        (body) {
          final valid = _signedResponse(
            signer,
            body: body,
            status: 'active',
            validationTime: validationTime,
          );
          final envelope = jsonDecode(valid.body) as Map<String, Object?>;
          envelope['signature'] = '${envelope['signature']}A';
          return LicenseHttpResponse(
            statusCode: 200,
            body: jsonEncode(envelope),
            contentType: 'application/json',
          );
        },
        (body) => _signedResponse(
          signer,
          body: body,
          status: 'active',
          validationTime: validationTime,
          keyId: 'unknown-key',
        ),
        (body) => _signedResponse(
          signer,
          body: body,
          status: 'active',
          validationTime: validationTime,
          productId: 'other_product',
        ),
        (body) => _signedResponse(
          signer,
          body: body,
          status: 'active',
          validationTime: validationTime,
          device: 'b' * 64,
        ),
      ];
      for (final response in cases) {
        final result =
            await _service(
              configuration,
              _FakeTransport((body, _) => response(body)),
              validationTime,
            ).validate(
              cachedRecord: signer.record(
                device: device,
                validatedAt: validationTime,
              ),
              deviceIdentifier: device,
            );
        expect(result.status, LicenseStatus.invalid);
      }
    },
  );

  test('material backward clock movement requires online validation', () async {
    final cached = signer
        .record(device: device, validatedAt: validationTime)
        .copyWith(
          lastAcceptedLocalTime: validationTime.add(const Duration(hours: 3)),
        );
    final result = await _service(
      configuration,
      _FakeTransport.networkFailure(),
      validationTime,
    ).validate(cachedRecord: cached, deviceIdentifier: device);
    expect(result.status, LicenseStatus.networkUnavailable);
    expect(result.errorCode, 'local_time_validation_required');
  });

  test('network timeout retries twice with asynchronous backoff', () async {
    final delays = <Duration>[];
    final transport = _FakeTransport.networkFailure();
    final service = HttpLicenseService(
      configuration: configuration,
      transport: transport,
      clock: () => validationTime,
      delay: (duration) async => delays.add(duration),
      randomBytes: (length) => Uint8List(length),
      requestTimeout: const Duration(milliseconds: 20),
    );
    final result = await service.validate(
      cachedRecord: signer.record(device: device, validatedAt: validationTime),
      deviceIdentifier: device,
    );
    expect(result.status, LicenseStatus.active);
    expect(transport.calls, 3);
    expect(delays, hasLength(2));
    expect(delays[0], lessThan(delays[1]));
  });

  test(
    'unsigned and malformed responses never activate the application',
    () async {
      final transport = _FakeTransport(
        (_, _) => const LicenseHttpResponse(
          statusCode: 200,
          body: '{"status":"active"}',
          contentType: 'application/json',
        ),
      );
      final result = await _service(configuration, transport, validationTime)
          .validate(
            cachedRecord: signer.record(
              device: device,
              validatedAt: validationTime,
            ),
            deviceIdentifier: device,
          );
      expect(result.status, LicenseStatus.invalid);
    },
  );
}

HttpLicenseService _service(
  LicenseClientConfiguration configuration,
  _FakeTransport transport,
  DateTime now,
) => HttpLicenseService(
  configuration: configuration,
  transport: transport,
  clock: () => now,
  delay: (_) async {},
  randomBytes: (length) =>
      Uint8List.fromList(List<int>.generate(length, (index) => index + 1)),
);

LicenseHttpResponse _signedResponse(
  _EntitlementSigner signer, {
  required Map<String, Object?> body,
  required String status,
  required DateTime validationTime,
  String keyId = 'test-key',
  String productId = 'speedybill',
  String? device,
}) {
  final envelope = signer.envelope(
    device: device ?? body['device_hash']! as String,
    nonce: body['request_nonce']! as String,
    status: status,
    validatedAt: validationTime,
    keyId: keyId,
    productId: productId,
  );
  return LicenseHttpResponse(
    statusCode: status == 'device_mismatch' ? 409 : 200,
    body: jsonEncode(envelope),
    contentType: 'application/json',
  );
}

class _FakeTransport implements LicenseHttpTransport {
  _FakeTransport(this.handler) : alwaysFails = false;
  _FakeTransport.networkFailure() : handler = null, alwaysFails = true;

  final LicenseHttpResponse Function(Map<String, Object?> body, Uri uri)?
  handler;
  final bool alwaysFails;
  int calls = 0;
  Map<String, Object?>? lastBody;

  @override
  Future<LicenseHttpResponse> post(
    Uri uri,
    Map<String, Object?> body, {
    required Duration timeout,
  }) async {
    calls++;
    lastBody = body;
    if (alwaysFails) throw const LicenseNetworkException();
    return handler!(body, uri);
  }
}

class _EntitlementSigner {
  _EntitlementSigner()
    : domain = ECDomainParameters('prime256v1'),
      privateKey = ECPrivateKey(BigInt.one, ECDomainParameters('prime256v1'));

  final ECDomainParameters domain;
  final ECPrivateKey privateKey;

  Map<String, Object?> get publicJwk {
    final point = domain.G;
    return {
      'kty': 'EC',
      'crv': 'P-256',
      'alg': 'ES256',
      'use': 'sig',
      'kid': 'test-key',
      'x': _base64(_integerBytes(point.x!.toBigInteger()!, 32)),
      'y': _base64(_integerBytes(point.y!.toBigInteger()!, 32)),
    };
  }

  LicenseRecord record({
    required String device,
    required DateTime validatedAt,
  }) {
    final envelopeJson = envelope(
      device: device,
      nonce: 'cached_entitlement_nonce_123',
      status: 'active',
      validatedAt: validatedAt,
    );
    final payload =
        jsonDecode(
              utf8.decode(
                base64Url.decode(
                  base64Url.normalize(envelopeJson['payload']! as String),
                ),
              ),
            )
            as Map<String, Object?>;
    return LicenseRecord(
      licenseIdentifier: 'SPBL-TEST-LICENCE',
      status: LicenseStatus.active,
      registeredDeviceIdentifier: device,
      registeredMobileNumber: '',
      activationDate: validatedAt,
      lastValidationDate: validatedAt,
      signedPayload: envelopeJson['payload']! as String,
      signedSignature: envelopeJson['signature']! as String,
      signingKeyId: envelopeJson['key_id']! as String,
      offlineValidUntil: DateTime.parse(
        payload['offline_valid_until']! as String,
      ),
      lastTrustedServerTime: validatedAt,
      lastAcceptedLocalTime: validatedAt,
      tokenVersion: 1,
      minimumSupportedAppVersion: '0.6.2',
      tokenId: 'tok_test',
    );
  }

  Map<String, Object?> envelope({
    required String device,
    required String nonce,
    required String status,
    required DateTime validatedAt,
    String keyId = 'test-key',
    String productId = 'speedybill',
  }) {
    final payload = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'alg': 'ES256',
          'token_id': 'tok_test',
          'licence_id': 'SPBL-TEST-LICENCE',
          'product_id': productId,
          'device_hash': device,
          'status': status,
          'issued_at': validatedAt.toIso8601String(),
          'server_validated_at': validatedAt.toIso8601String(),
          'offline_valid_until': validatedAt
              .add(const Duration(days: 7))
              .toIso8601String(),
          'minimum_app_version': '0.6.2',
          'token_version': 1,
          'request_nonce': nonce,
          'signing_key_id': keyId,
          'critical': [
            'alg',
            'product_id',
            'device_hash',
            'status',
            'offline_valid_until',
            'token_version',
            'request_nonce',
            'signing_key_id',
          ],
        }),
      ),
    );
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
      'key_id': keyId,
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
