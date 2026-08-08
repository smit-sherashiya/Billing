import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/features/licensing/data/fake_license_service.dart';
import 'package:dreamt_billing/features/licensing/data/unconfigured_license_service.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normal debug provider selects the fake licence service', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(licenseServiceProvider), isA<FakeLicenseService>());
  });

  test('non-debug provider selection remains fail closed', () {
    final service = createLicenseService(debugMode: false);

    expect(service, isA<UnconfiguredLicenseService>());
    expect(service, isNot(isA<FakeLicenseService>()));
  });

  test('debug fake activates the documented development licence', () async {
    final service = FakeLicenseService();
    final result = await service.activate(
      activationCode: FakeLicenseService.developmentLicenseIdentifier,
      deviceIdentifier: 'test-device',
    );

    expect(result.status, LicenseStatus.active);
    expect(result.record?.registeredDeviceIdentifier, 'test-device');
    expect(result.record?.activationDate, isNotNull);
  });

  test('debug fake defaults a persisted non-debug licence to active', () async {
    final service = FakeLicenseService();
    final result = await service.validate(
      cachedRecord: _cached(licenseIdentifier: 'SPBL-PERSISTED-LICENCE'),
      deviceIdentifier: 'test-device',
    );

    expect(result.status, LicenseStatus.active);
    expect(result.errorCode, isNull);
    expect(result.record?.errorCode, isNull);
  });

  test('fake supports explicitly forced invalid validation', () async {
    final service = FakeLicenseService(
      forcedValidationStatus: LicenseStatus.invalid,
    );
    final result = await service.validate(
      cachedRecord: _cached(),
      deviceIdentifier: 'test-device',
    );

    expect(result.status, LicenseStatus.invalid);
    expect(result.errorCode, 'debug_forced_status');
  });

  test('fake supports explicitly forced suspended validation', () async {
    final service = FakeLicenseService(
      forcedValidationStatus: LicenseStatus.suspended,
    );
    final result = await service.validate(
      cachedRecord: _cached(),
      deviceIdentifier: 'test-device',
    );

    expect(result.status, LicenseStatus.suspended);
    expect(result.errorCode, 'debug_forced_status');
  });

  test('fake supports network-unavailable validation for tests', () async {
    final service = FakeLicenseService(
      forcedValidationStatus: LicenseStatus.networkUnavailable,
    );
    final result = await service.validate(
      cachedRecord: _cached(),
      deviceIdentifier: 'test-device',
    );

    expect(result.status, LicenseStatus.networkUnavailable);
    expect(result.isActive, isFalse);
  });

  test('fake supports revoked validation for tests', () async {
    final service = FakeLicenseService(
      forcedValidationStatus: LicenseStatus.revoked,
    );
    final result = await service.validate(
      cachedRecord: _cached(),
      deviceIdentifier: 'test-device',
    );

    expect(result.status, LicenseStatus.revoked);
  });

  test(
    'unconfigured release service fails closed with a configuration error',
    () async {
      final service = UnconfiguredLicenseService();
      final result = await service.validate(
        cachedRecord: _cached(),
        deviceIdentifier: 'test-device',
      );

      expect(service.isConfigured, isFalse);
      expect(result.status, LicenseStatus.serverError);
      expect(
        result.errorCode,
        UnconfiguredLicenseService.configurationErrorCode,
      );
    },
  );
}

LicenseRecord _cached({
  String licenseIdentifier = FakeLicenseService.developmentLicenseIdentifier,
}) => LicenseRecord(
  licenseIdentifier: licenseIdentifier,
  status: LicenseStatus.active,
  registeredDeviceIdentifier: 'test-device',
  registeredMobileNumber: '',
  activationDate: null,
  lastValidationDate: null,
);
