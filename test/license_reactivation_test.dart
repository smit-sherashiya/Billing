import 'package:dreamt_billing/app/providers.dart';
import 'package:dreamt_billing/app/router.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/licensing/data/drift_license_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:dreamt_billing/features/licensing/domain/license_service.dart';
import 'package:dreamt_billing/features/licensing/presentation/license_screens.dart';
import 'package:dreamt_billing/features/startup/application/app_coordinator.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app_coordinator.dart';

void main() {
  testWidgets('invalid legacy cache can reach the activation screen', (
    tester,
  ) async {
    final coordinator = testCoordinator(authenticated: false)
      ..licenseStatus = LicenseStatus.invalid
      ..statusMessage = 'The licence details could not be verified.'
      ..errorCode = 'invalid_licence';
    final container = ProviderContainer(
      overrides: [appCoordinatorProvider.overrideWith((ref) => coordinator)],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Licence invalid'), findsOneWidget);
    expect(find.text('Activate Licence'), findsOneWidget);

    await tester.tap(find.text('Activate Licence'));
    await tester.pumpAndSettle();

    expect(find.text('Activate this computer'), findsOneWidget);
    expect(find.text('Activation code'), findsOneWidget);
    expect(coordinator.licenseStatus, LicenseStatus.notActivated);
  });

  testWidgets(
    'suspended revoked and device mismatch licences cannot start activation',
    (tester) async {
      for (final status in [
        LicenseStatus.suspended,
        LicenseStatus.revoked,
        LicenseStatus.deviceMismatch,
      ]) {
        final coordinator = testCoordinator(authenticated: false)
          ..licenseStatus = status;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appCoordinatorProvider.overrideWith((ref) => coordinator),
            ],
            child: const MaterialApp(home: LicenseRestrictedScreen()),
          ),
        );
        await tester.pump();

        expect(find.text('Check Licence Again'), findsOneWidget);
        expect(find.text('Activate Licence'), findsNothing);
        expect(coordinator.beginLicenseActivation(), isFalse);
        expect(coordinator.licenseStatus, status);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  test(
    'successful activation replaces only licence cache and preserves business tables',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftLicenseRepository(database);
      final now = DateTime.utc(2026, 8, 3, 12);
      const device = 'test-device';
      final obsolete = LicenseRecord(
        licenseIdentifier: 'PREPRODUCTION-LICENCE',
        status: LicenseStatus.active,
        registeredDeviceIdentifier: device,
        registeredMobileNumber: '',
        activationDate: now.subtract(const Duration(days: 30)),
        lastValidationDate: now.subtract(const Duration(days: 30)),
      );
      final replacement = LicenseRecord(
        licenseIdentifier: 'SPBL-NEW-LIFETIME-LICENCE',
        status: LicenseStatus.active,
        registeredDeviceIdentifier: device,
        registeredMobileNumber: '',
        activationDate: now,
        lastValidationDate: now,
        signedPayload: 'test-signed-payload',
        signedSignature: 'test-signature',
        signingKeyId: 'test-key-id',
        offlineValidUntil: now.add(const Duration(days: 7)),
      );
      await repository.save(obsolete);
      await database
          .into(database.appUsers)
          .insert(
            AppUsersCompanion.insert(
              username: 'existing-owner',
              passwordHash: 'existing-password-hash',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await database
          .into(database.parties)
          .insert(
            PartiesCompanion.insert(
              partyName: 'Existing Customer',
              normalizedName: 'existing customer',
              createdAt: now,
              updatedAt: now,
            ),
          );
      await database
          .into(database.appSettings)
          .insert(
            AppSettingsCompanion.insert(
              settingKey: 'existing-setting',
              settingValue: 'preserve-me',
              updatedAt: now,
            ),
          );
      final businessBefore = await _snapshotNonLicenceTables(database);
      final coordinator = AppCoordinator(
        licenseService: _ReplacementLicenseService(replacement, now),
        licenseRepository: repository,
        deviceIdentityService: const FixedDeviceIdentityService(device),
        authenticationRepository: TestAuthenticationRepository(),
        businessProfileRepository: TestBusinessProfileRepository(),
      );
      addTearDown(coordinator.dispose);

      await coordinator.initialize();
      expect(coordinator.licenseStatus, LicenseStatus.invalid);
      final rejectedCache = await repository.getCached();
      expect(rejectedCache?.licenseIdentifier, obsolete.licenseIdentifier);
      expect(rejectedCache?.status, LicenseStatus.invalid);
      expect(coordinator.beginLicenseActivation(), isTrue);

      final activated = await coordinator.activate(
        activationCode: 'test-activation-code',
      );

      expect(activated, isTrue);
      expect(coordinator.licenseStatus, LicenseStatus.active);
      final cacheRows = await database.select(database.licenceCache).get();
      expect(cacheRows, hasLength(1));
      expect(cacheRows.single.licenceIdentifier, replacement.licenseIdentifier);
      expect(cacheRows.single.signedPayload, replacement.signedPayload);
      expect(await _snapshotNonLicenceTables(database), businessBefore);
    },
  );
}

class _ReplacementLicenseService implements LicenseService {
  const _ReplacementLicenseService(this.replacement, this.now);

  final LicenseRecord replacement;
  final DateTime now;

  @override
  bool get isConfigured => true;

  @override
  Future<LicenseValidationResult> activate({
    required String activationCode,
    required String deviceIdentifier,
  }) async {
    return LicenseValidationResult(
      status: LicenseStatus.active,
      checkedAt: now,
      record: replacement,
    );
  }

  @override
  Future<LicenseValidationResult> validate({
    required LicenseRecord cachedRecord,
    required String deviceIdentifier,
  }) async {
    return LicenseValidationResult(
      status: LicenseStatus.invalid,
      checkedAt: now,
      record: cachedRecord.copyWith(
        status: LicenseStatus.invalid,
        lastValidationDate: now,
        errorCode: 'invalid_licence',
      ),
      errorCode: 'invalid_licence',
      message: 'The licence details could not be verified.',
    );
  }
}

Future<Map<String, List<Map<String, Object?>>>> _snapshotNonLicenceTables(
  AppDatabase database,
) async {
  final tableRows = await database
      .customSelect(
        "SELECT name FROM sqlite_master "
        "WHERE type = 'table' AND name NOT LIKE 'sqlite_%' "
        "AND name <> 'licence_cache' ORDER BY name",
      )
      .get();
  final snapshot = <String, List<Map<String, Object?>>>{};
  for (final tableRow in tableRows) {
    final tableName = tableRow.read<String>('name');
    final quotedName = tableName.replaceAll('"', '""');
    final rows = await database
        .customSelect('SELECT * FROM "$quotedName" ORDER BY rowid')
        .get();
    snapshot[tableName] = [for (final row in rows) Map.of(row.data)];
  }
  return snapshot;
}
