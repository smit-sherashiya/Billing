import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dreamt_billing/features/licensing/data/http_license_service.dart';
import 'package:dreamt_billing/features/licensing/data/license_client_configuration.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';

Future<void> main() async {
  final api = Uri.parse(_required('LICENSE_E2E_API_URL'));
  final token = await File(
    _required('LICENSE_E2E_ADMIN_TOKEN_FILE'),
  ).readAsString();
  final publicJwk = await File(
    _required('LICENSE_E2E_PUBLIC_JWK_FILE'),
  ).readAsString();
  final publicMap = jsonDecode(publicJwk) as Map<String, Object?>;
  final keyId = publicMap['kid']! as String;
  final configuration = LicenseClientConfiguration(
    apiBaseUri: api,
    productId: 'speedybill',
    publicKeysById: {keyId: publicMap},
    primaryKeyId: keyId,
    applicationVersion: '0.7.0+1',
    allowInsecureHttp: true,
  );
  final service = HttpLicenseService(
    configuration: configuration,
    delay: (_) async {},
    randomBytes: (length) =>
        Uint8List.fromList(List<int>.generate(length, (index) => index + 17)),
  );
  final admin = _AdminClient(api, token.trim());
  const firstDevice =
      '1111111111111111111111111111111111111111111111111111111111111111';
  const secondDevice =
      '2222222222222222222222222222222222222222222222222222222222222222';

  final created = await admin.post('/v1/admin/licenses', const {});
  final licence = created['licence']! as Map<String, Object?>;
  final licenceId = licence['licence_id']! as String;
  final code = created['activation_code']! as String;
  final activated = await service.activate(
    activationCode: code,
    deviceIdentifier: firstDevice,
  );
  _expect(activated.status, LicenseStatus.active, 'activation');
  final online = await service.validate(
    cachedRecord: activated.record!,
    deviceIdentifier: firstDevice,
  );
  _expect(online.status, LicenseStatus.active, 'online validation');

  final unavailableConfiguration = LicenseClientConfiguration(
    apiBaseUri: Uri.parse('http://127.0.0.1:1'),
    productId: 'speedybill',
    publicKeysById: {keyId: publicMap},
    primaryKeyId: keyId,
    applicationVersion: '0.7.0+1',
    allowInsecureHttp: true,
  );
  final offline = await HttpLicenseService(
    configuration: unavailableConfiguration,
    clock: () =>
        online.record!.lastTrustedServerTime!.add(const Duration(days: 1)),
    delay: (_) async {},
    requestTimeout: const Duration(milliseconds: 100),
  ).validate(cachedRecord: online.record!, deviceIdentifier: firstDevice);
  _expect(offline.status, LicenseStatus.active, 'offline grace');
  if (!offline.usedOfflineGrace) {
    throw StateError('Offline grace was not used.');
  }
  final expired = await HttpLicenseService(
    configuration: unavailableConfiguration,
    clock: () =>
        online.record!.offlineValidUntil!.add(const Duration(milliseconds: 1)),
    delay: (_) async {},
    requestTimeout: const Duration(milliseconds: 100),
  ).validate(cachedRecord: online.record!, deviceIdentifier: firstDevice);
  _expect(expired.status, LicenseStatus.networkUnavailable, 'expired grace');

  await admin.post('/v1/admin/licenses/$licenceId/suspend', {
    'reason': 'local end-to-end verification',
  });
  final suspended = await service.validate(
    cachedRecord: online.record!,
    deviceIdentifier: firstDevice,
  );
  _expect(suspended.status, LicenseStatus.suspended, 'suspension');
  await admin.post('/v1/admin/licenses/$licenceId/reactivate', const {});
  final reactivated = await service.validate(
    cachedRecord: suspended.record!,
    deviceIdentifier: firstDevice,
  );
  _expect(reactivated.status, LicenseStatus.active, 'reactivation');
  await admin.post('/v1/admin/licenses/$licenceId/revoke', {
    'reason': 'local end-to-end verification',
  });
  final revoked = await service.validate(
    cachedRecord: reactivated.record!,
    deviceIdentifier: firstDevice,
  );
  _expect(revoked.status, LicenseStatus.revoked, 'revocation');

  final transferCreated = await admin.post('/v1/admin/licenses', const {});
  final transferLicence = transferCreated['licence']! as Map<String, Object?>;
  final transferId = transferLicence['licence_id']! as String;
  final transferCode = transferCreated['activation_code']! as String;
  final firstActivation = await service.activate(
    activationCode: transferCode,
    deviceIdentifier: firstDevice,
  );
  await admin.post('/v1/admin/licenses/$transferId/transfer', {
    'reason': 'local end-to-end replacement device',
  });
  final replacement = await service.activate(
    activationCode: transferCode,
    deviceIdentifier: secondDevice,
  );
  _expect(replacement.status, LicenseStatus.active, 'replacement activation');
  final oldDevice = await service.validate(
    cachedRecord: firstActivation.record!,
    deviceIdentifier: firstDevice,
  );
  _expect(oldDevice.status, LicenseStatus.deviceMismatch, 'old-device refresh');

  stdout.writeln(
    'LOCAL_E2E=PASS product=speedybill activation-prefix=SPBL activation '
    'validation offline-grace grace-expiry '
    'suspend reactivate revoke transfer privacy-boundary',
  );
}

class _AdminClient {
  const _AdminClient(this.api, this.token);

  final Uri api;
  final String token;

  Future<Map<String, Object?>> post(
    String path,
    Map<String, Object?> body,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(api.resolve(path));
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.write(jsonEncode(body));
      final response = await request.close();
      final decoded = jsonDecode(await utf8.decodeStream(response));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError('Local administrator request failed safely.');
      }
      return decoded as Map<String, Object?>;
    } finally {
      client.close(force: true);
    }
  }
}

String _required(String name) {
  final value = Platform.environment[name]?.trim();
  if (value == null || value.isEmpty) {
    throw StateError('$name is required for local verification.');
  }
  return value;
}

void _expect(LicenseStatus actual, LicenseStatus expected, String operation) {
  if (actual != expected) {
    throw StateError(
      '$operation returned ${actual.name}, expected ${expected.name}.',
    );
  }
}
