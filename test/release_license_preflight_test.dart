import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../tool/release_license_preflight.dart';

void main() {
  test('accepts the approved public-only production configuration', () {
    final result = _validate();

    expect(result.isSuccess, isTrue, reason: result.errors.join(', '));
  });

  test('rejects unsafe production URL variants', () {
    for (final url in [
      'http://licensing.speedybill.example',
      'https://localhost',
      'https://127.0.0.1',
      'https://licensing-staging.speedybill.example',
      'https://speedybill.workers.dev',
      'https://licensing.speedybill.example/v1',
    ]) {
      expect(
        _validate(overrides: {'LICENSE_API_BASE_URL': url}).isSuccess,
        isFalse,
      );
    }
  });

  test(
    'rejects wrong product and staging, debug, fake, or unapproved keys',
    () {
      for (final keyId in [
        'speedybill-staging-2026-01',
        'speedybill-debug-key',
        'fake-key',
        'another-production-key',
      ]) {
        expect(
          _validate(overrides: {'LICENSE_KEY_ID': keyId}).isSuccess,
          isFalse,
        );
      }
      expect(
        _validate(
          overrides: {'LICENSE_PRODUCT_ID': 'speedybill_staging'},
        ).isSuccess,
        isFalse,
      );
    },
  );

  test('rejects private, malformed, or non-P-256 ES256 JWK material', () {
    final cases = [
      {..._publicJwk(), 'd': 'private-material-is-forbidden'},
      {..._publicJwk(), 'alg': 'ES384'},
      {..._publicJwk(), 'crv': 'P-384'},
      {..._publicJwk(), 'x': _base64Url(Uint8List(32))},
      {
        ..._publicJwk(),
        'key_ops': ['sign'],
      },
      {
        'keys': [_publicJwk()],
        'd': 'private-material-is-forbidden',
      },
    ];

    for (final jwk in cases) {
      expect(
        _validate(
          overrides: {'LICENSE_VERIFY_PUBLIC_KEY': jsonEncode(jwk)},
        ).isSuccess,
        isFalse,
      );
    }
  });

  test('rejects server secrets or other unexpected build fields', () {
    final result = _validate(
      overrides: {'RECOVERY_CODE_PEPPER': 'must-never-be-a-client-input'},
    );

    expect(result.isSuccess, isFalse);
    expect(result.errors, contains('defines_fields_invalid'));
  });

  test('fails closed while production host or key approval is unresolved', () {
    final policy = {
      'schema_version': 1,
      'approved_production_host': 'REPLACE_WITH_APPROVED_PRODUCTION_HOST',
      'approved_production_key_id': 'REPLACE_WITH_APPROVED_PRODUCTION_KEY_ID',
    };

    expect(
      validateReleaseLicenseConfiguration(
        definesJson: jsonEncode(_defines()),
        policyJson: jsonEncode(policy),
      ).isSuccess,
      isFalse,
    );
  });

  test('rejects unexpected production-policy fields', () {
    final policy = {
      'schema_version': 1,
      'approved_production_host': 'licensing.speedybill.example',
      'approved_production_key_id': 'speedybill-production-2026-01',
      'ADMIN_API_TOKEN': 'must-never-be-a-release-policy-input',
    };

    final result = validateReleaseLicenseConfiguration(
      definesJson: jsonEncode(_defines()),
      policyJson: jsonEncode(policy),
    );

    expect(result.isSuccess, isFalse);
    expect(result.errors, contains('policy_fields_invalid'));
  });
}

ReleaseLicensePreflightResult _validate({
  Map<String, Object?> overrides = const {},
}) {
  final defines = _defines()..addAll(overrides);
  return validateReleaseLicenseConfiguration(
    definesJson: jsonEncode(defines),
    policyJson: jsonEncode({
      'schema_version': 1,
      'approved_production_host': 'licensing.speedybill.example',
      'approved_production_key_id': 'speedybill-production-2026-01',
    }),
  );
}

Map<String, Object?> _defines() => {
  'LICENSE_API_BASE_URL': 'https://licensing.speedybill.example',
  'LICENSE_PRODUCT_ID': 'speedybill',
  'LICENSE_KEY_ID': 'speedybill-production-2026-01',
  'LICENSE_VERIFY_PUBLIC_KEY': jsonEncode(_publicJwk()),
};

Map<String, Object?> _publicJwk() => {
  'kty': 'EC',
  'crv': 'P-256',
  'alg': 'ES256',
  'use': 'sig',
  'kid': 'speedybill-production-2026-01',
  'x': _base64Url(
    _hex('6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296'),
  ),
  'y': _base64Url(
    _hex('4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5'),
  ),
};

Uint8List _hex(String value) => Uint8List.fromList([
  for (var index = 0; index < value.length; index += 2)
    int.parse(value.substring(index, index + 2), radix: 16),
]);

String _base64Url(Uint8List value) =>
    base64UrlEncode(value).replaceAll('=', '');
