import 'dart:convert';

import '../../../app/app_metadata.dart';

class LicenseClientConfiguration {
  LicenseClientConfiguration({
    required this.apiBaseUri,
    required this.productId,
    required this.publicKeysById,
    required this.primaryKeyId,
    required this.applicationVersion,
    this.allowInsecureHttp = false,
  });

  factory LicenseClientConfiguration.fromEnvironment() {
    const baseUrl = String.fromEnvironment('LICENSE_API_BASE_URL');
    const productId = String.fromEnvironment('LICENSE_PRODUCT_ID');
    const publicKeyJson = String.fromEnvironment('LICENSE_VERIFY_PUBLIC_KEY');
    const keyId = String.fromEnvironment('LICENSE_KEY_ID');
    Uri? uri;
    Map<String, Map<String, Object?>> keys = const {};
    try {
      uri = Uri.parse(baseUrl);
      keys = parsePublicKeys(publicKeyJson);
    } on Object {
      uri = null;
    }
    return LicenseClientConfiguration(
      apiBaseUri: uri,
      productId: productId,
      publicKeysById: keys,
      primaryKeyId: keyId,
      applicationVersion: AppMetadata.version,
    );
  }

  final Uri? apiBaseUri;
  final String productId;
  final Map<String, Map<String, Object?>> publicKeysById;
  final String primaryKeyId;
  final String applicationVersion;
  final bool allowInsecureHttp;

  String? get validationError {
    final uri = apiBaseUri;
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'https' &&
            !(allowInsecureHttp && uri.scheme == 'http'))) {
      return 'license_api_url_invalid';
    }
    if (!RegExp(r'^[a-z0-9_]{1,64}$').hasMatch(productId)) {
      return 'license_product_invalid';
    }
    if (primaryKeyId.isEmpty || !publicKeysById.containsKey(primaryKeyId)) {
      return 'license_key_id_invalid';
    }
    for (final entry in publicKeysById.entries) {
      final key = entry.value;
      if (key['kty'] != 'EC' ||
          key['crv'] != 'P-256' ||
          (key['alg'] != null && key['alg'] != 'ES256') ||
          key['x'] is! String ||
          key['y'] is! String ||
          key.containsKey('d')) {
        return 'license_public_key_invalid';
      }
    }
    return null;
  }

  bool get isConfigured => validationError == null;

  Uri endpoint(String path) {
    final base = apiBaseUri!;
    final prefix = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(path: '$prefix$path', query: null, fragment: null);
  }

  static Map<String, Map<String, Object?>> parsePublicKeys(String source) {
    final decoded = jsonDecode(source);
    final values = decoded is Map<String, Object?> && decoded['keys'] is List
        ? decoded['keys'] as List<Object?>
        : <Object?>[decoded];
    final result = <String, Map<String, Object?>>{};
    for (final value in values) {
      if (value is! Map) throw const FormatException('Invalid JWK.');
      final key = value.map((key, value) => MapEntry('$key', value));
      final keyId = key['kid'];
      if (keyId is! String || keyId.isEmpty || result.containsKey(keyId)) {
        throw const FormatException('Invalid JWK key identifier.');
      }
      result[keyId] = key;
    }
    return Map.unmodifiable(result);
  }
}
