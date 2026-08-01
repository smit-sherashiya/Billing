import 'package:dreamt_billing/features/licensing/data/fake_license_service.dart';
import 'package:dreamt_billing/features/licensing/data/unconfigured_license_service.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

LicenseRecord _cached() => const LicenseRecord(
  licenseIdentifier: FakeLicenseService.developmentLicenseIdentifier,
  status: LicenseStatus.active,
  registeredDeviceIdentifier: 'test-device',
  registeredMobileNumber: '',
  activationDate: null,
  lastValidationDate: null,
);
