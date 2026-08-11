import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const _requiredDefineNames = {
  'LICENSE_API_BASE_URL',
  'LICENSE_PRODUCT_ID',
  'LICENSE_KEY_ID',
  'LICENSE_VERIFY_PUBLIC_KEY',
};

const _requiredPolicyNames = {
  'schema_version',
  'approved_production_host',
  'approved_production_key_id',
};

const _unsafeEnvironmentPattern =
    r'(^|[._-])(staging|stage|dev|development|test|testing|local|localhost|fake|debug)([._-]|$)';

class ReleaseLicensePreflightResult {
  const ReleaseLicensePreflightResult(this.errors);

  final List<String> errors;

  bool get isSuccess => errors.isEmpty;
}

ReleaseLicensePreflightResult validateReleaseLicenseConfiguration({
  required String definesJson,
  required String policyJson,
}) {
  final errors = <String>[];
  final defines = _decodeObject(definesJson, 'defines_json_invalid', errors);
  final policy = _decodeObject(policyJson, 'policy_json_invalid', errors);
  if (defines == null || policy == null) {
    return ReleaseLicensePreflightResult(List.unmodifiable(errors));
  }

  if (defines.keys.toSet().difference(_requiredDefineNames).isNotEmpty ||
      _requiredDefineNames.difference(defines.keys.toSet()).isNotEmpty) {
    errors.add('defines_fields_invalid');
  }

  final approvedHost = policy['approved_production_host'];
  final approvedKeyId = policy['approved_production_key_id'];
  if (policy.keys.toSet().difference(_requiredPolicyNames).isNotEmpty ||
      _requiredPolicyNames.difference(policy.keys.toSet()).isNotEmpty ||
      policy['schema_version'] != 1 ||
      approvedHost is! String ||
      approvedKeyId is! String) {
    errors.add('policy_fields_invalid');
  }

  final normalizedApprovedHost = approvedHost is String
      ? approvedHost.trim().toLowerCase()
      : '';
  final normalizedApprovedKeyId = approvedKeyId is String
      ? approvedKeyId.trim()
      : '';
  if (_isPlaceholder(normalizedApprovedHost) ||
      !_isValidProductionHost(normalizedApprovedHost) ||
      _isUnsafeHost(normalizedApprovedHost)) {
    errors.add('approved_host_unresolved_or_unsafe');
  }
  if (_isPlaceholder(normalizedApprovedKeyId) ||
      !_isValidKeyId(normalizedApprovedKeyId) ||
      _isUnsafeIdentifier(normalizedApprovedKeyId)) {
    errors.add('approved_key_id_unresolved_or_unsafe');
  }

  final baseUrl = defines['LICENSE_API_BASE_URL'];
  Uri? uri;
  if (baseUrl is String) {
    uri = Uri.tryParse(baseUrl);
  }
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.path.isNotEmpty && uri.path != '/') ||
      uri.hasPort && uri.port != 443) {
    errors.add('license_api_url_invalid');
  } else {
    final host = uri.host.toLowerCase();
    if (_isUnsafeHost(host)) errors.add('license_api_host_unsafe');
    if (host != normalizedApprovedHost) {
      errors.add('license_api_host_not_approved');
    }
  }

  if (defines['LICENSE_PRODUCT_ID'] != 'speedybill') {
    errors.add('license_product_id_invalid');
  }

  final primaryKeyId = defines['LICENSE_KEY_ID'];
  if (primaryKeyId is! String ||
      primaryKeyId.isEmpty ||
      !_isValidKeyId(primaryKeyId) ||
      _isUnsafeIdentifier(primaryKeyId)) {
    errors.add('license_key_id_unsafe');
  }
  if (primaryKeyId != normalizedApprovedKeyId) {
    errors.add('license_key_id_not_approved');
  }

  final publicJwkSource = defines['LICENSE_VERIFY_PUBLIC_KEY'];
  if (publicJwkSource is! String) {
    errors.add('license_public_jwk_must_be_json_string');
  } else {
    _validatePublicJwkSet(publicJwkSource, primaryKeyId, errors);
  }

  return ReleaseLicensePreflightResult(List.unmodifiable(errors.toSet()));
}

void _validatePublicJwkSet(
  String source,
  Object? primaryKeyId,
  List<String> errors,
) {
  Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on Object {
    errors.add('license_public_jwk_json_invalid');
    return;
  }

  if (decoded is Map && decoded.containsKey('d')) {
    errors.add('license_public_jwk_invalid');
  }

  final values = decoded is Map<String, Object?> && decoded['keys'] is List
      ? decoded['keys'] as List<Object?>
      : <Object?>[decoded];
  if (values.isEmpty) {
    errors.add('license_public_jwk_empty');
    return;
  }

  final keyIds = <String>{};
  for (final value in values) {
    if (value is! Map) {
      errors.add('license_public_jwk_invalid');
      continue;
    }
    final key = value.map((name, value) => MapEntry('$name', value));
    final keyId = key['kid'];
    if (keyId is! String ||
        keyId.isEmpty ||
        !_isValidKeyId(keyId) ||
        !keyIds.add(keyId) ||
        _isUnsafeIdentifier(keyId) ||
        key['kty'] != 'EC' ||
        key['crv'] != 'P-256' ||
        key['alg'] != 'ES256' ||
        key['use'] != 'sig' ||
        key.containsKey('d') ||
        !_hasVerifyOnlyKeyOperations(key['key_ops']) ||
        !_isValidP256Point(key['x'], key['y'])) {
      errors.add('license_public_jwk_invalid');
    }
  }
  if (primaryKeyId is! String || !keyIds.contains(primaryKeyId)) {
    errors.add('license_primary_key_missing');
  }
}

bool _hasVerifyOnlyKeyOperations(Object? value) {
  if (value == null) return true;
  return value is List &&
      value.isNotEmpty &&
      value.every((operation) => operation == 'verify');
}

bool _isValidP256Point(Object? xValue, Object? yValue) {
  if (xValue is! String || yValue is! String) return false;
  try {
    final xBytes = _decodeBase64Url(xValue);
    final yBytes = _decodeBase64Url(yValue);
    if (xBytes.length != 32 || yBytes.length != 32) return false;
    final x = _decodeUnsigned(xBytes);
    final y = _decodeUnsigned(yBytes);
    final p = BigInt.parse(
      'FFFFFFFF00000001000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFF',
      radix: 16,
    );
    final b = BigInt.parse(
      '5AC635D8AA3A93E7B3EBBD55769886BC651D06B0CC53B0F63BCE3C3E27D2604B',
      radix: 16,
    );
    if (x >= p || y >= p) return false;
    final left = (y * y) % p;
    final right = ((x * x % p) * x - BigInt.from(3) * x + b) % p;
    return left == right;
  } on Object {
    return false;
  }
}

Uint8List _decodeBase64Url(String value) {
  if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(value)) {
    throw const FormatException('Invalid base64url.');
  }
  return Uint8List.fromList(base64Url.decode(base64Url.normalize(value)));
}

BigInt _decodeUnsigned(Uint8List bytes) {
  var value = BigInt.zero;
  for (final byte in bytes) {
    value = (value << 8) | BigInt.from(byte);
  }
  return value;
}

Map<String, Object?>? _decodeObject(
  String source,
  String error,
  List<String> errors,
) {
  try {
    final decoded = jsonDecode(source);
    if (decoded is! Map) throw const FormatException('Expected object.');
    return decoded.map((key, value) => MapEntry('$key', value));
  } on Object {
    errors.add(error);
    return null;
  }
}

bool _isPlaceholder(String value) =>
    value.isEmpty || value.toUpperCase().contains('REPLACE_WITH_');

bool _isValidProductionHost(String host) => RegExp(
  r'^(?=.{1,253}$)(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+'
  r'[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$',
).hasMatch(host);

bool _isValidKeyId(String value) =>
    RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{2,127}$').hasMatch(value);

bool _isUnsafeHost(String host) {
  if (host.isEmpty ||
      host == 'localhost' ||
      host.endsWith('.localhost') ||
      host == '127.0.0.1' ||
      host == '::1' ||
      host.endsWith('.workers.dev')) {
    return true;
  }
  return RegExp(_unsafeEnvironmentPattern, caseSensitive: false).hasMatch(host);
}

bool _isUnsafeIdentifier(String value) =>
    RegExp(_unsafeEnvironmentPattern, caseSensitive: false).hasMatch(value);

Future<void> main(List<String> arguments) async {
  final options = _parseArguments(arguments);
  final definesPath = options['defines'];
  final policyPath = options['policy'];
  if (definesPath == null || policyPath == null) {
    stderr.writeln(
      'Usage: dart run tool/release_license_preflight.dart '
      '--defines <public-defines.json> --policy <production-policy.json>',
    );
    exitCode = 64;
    return;
  }

  try {
    final result = validateReleaseLicenseConfiguration(
      definesJson: await File(definesPath).readAsString(),
      policyJson: await File(policyPath).readAsString(),
    );
    if (!result.isSuccess) {
      stderr.writeln(
        'Release licensing preflight failed: ${result.errors.join(', ')}',
      );
      exitCode = 1;
      return;
    }
    stdout.writeln('Release licensing preflight passed.');
  } on Object {
    stderr.writeln('Release licensing preflight failed: input_unreadable');
    exitCode = 1;
  }
}

Map<String, String> _parseArguments(List<String> arguments) {
  final result = <String, String>{};
  for (var index = 0; index + 1 < arguments.length; index += 2) {
    final name = arguments[index];
    if (name == '--defines' || name == '--policy') {
      result[name.substring(2)] = arguments[index + 1];
    }
  }
  return result;
}
