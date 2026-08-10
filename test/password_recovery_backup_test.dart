import 'dart:io';
import 'dart:typed_data';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/authentication/data/drift_password_recovery_repository.dart';
import 'package:dreamt_billing/features/authentication/data/http_password_recovery_service.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
import 'package:dreamt_billing/features/authentication/domain/password_recovery_models.dart';
import 'package:dreamt_billing/features/backup/data/sqlite_snapshot_service.dart';
import 'package:dreamt_billing/features/licensing/data/drift_license_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'helpers/password_recovery_test_support.dart';

void main() {
  test(
    'backup snapshots challenge metadata but stale metadata cannot reset locally',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'speedybill_recovery_backup_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final databaseFile = File(
        '${directory.path}${Platform.pathSeparator}app.db',
      );
      final snapshotFile = File(
        '${directory.path}${Platform.pathSeparator}old.dbbackup',
      );
      final database = AppDatabase(NativeDatabase(databaseFile));
      var databaseClosed = false;
      addTearDown(() async {
        if (!databaseClosed) await database.close();
      });
      final now = DateTime.utc(2026, 8, 9, 10);
      final hasher = Pbkdf2PasswordHasher(iterations: 100000);
      final authentication = DriftAuthenticationRepository(
        database,
        hasher,
        clock: () => now,
      );
      await authentication.provisionInitialUser(
        username: 'owner',
        password: 'old-password',
      );
      final licences = DriftLicenseRepository(database);
      await licences.save(_license(now));
      final recoveryRepository = DriftPasswordRecoveryRepository(
        database,
        clock: () => now,
      );
      final signer = RecoveryTestSigner();
      late PasswordRecoveryChallenge challenge;
      final transport = RecoveryTestTransport((body, uri) {
        if (uri.path.endsWith('/requests')) {
          return recoveryJsonResponse(201, {
            'recovery_request_id': 'recovery_${'b' * 24}',
            'support_reference': 'RCV-BACKUP22',
            'request_expires_at': now
                .add(const Duration(hours: 24))
                .toIso8601String(),
          });
        }
        return recoveryJsonResponse(
          200,
          signer.envelope(signer.claims(challenge, now)),
        );
      });
      final service = HttpPasswordRecoveryService(
        configuration: recoveryTestConfiguration(signer),
        licenseRepository: licences,
        deviceIdentityService: const FixedDeviceIdentityService(
          recoveryTestDevice,
        ),
        recoveryRepository: recoveryRepository,
        passwordHasher: hasher,
        transport: transport,
        clock: () => now,
        randomBytes: (length) => Uint8List(length),
      );
      challenge = await service.createRequest(username: 'owner');
      await SqliteSnapshotService(database).createSnapshot(snapshotFile);

      final rawSnapshot = sqlite.sqlite3.open(
        snapshotFile.path,
        mode: sqlite.OpenMode.readOnly,
      );
      expect(
        rawSnapshot
            .select(
              'SELECT COUNT(*) AS count FROM password_recovery_challenges',
            )
            .single['count'],
        1,
      );
      expect(
        rawSnapshot
            .select('SELECT state FROM password_recovery_challenges')
            .single['state'],
        'pending',
      );
      rawSnapshot.close();

      await service.redeemAndReset(
        challenge: challenge,
        authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
        newPassword: 'new-password',
        confirmedPassword: 'new-password',
      );
      expect(
        (await authentication.authenticate(
          username: 'owner',
          password: 'new-password',
        )).status,
        AuthenticationStatus.success,
      );
      await database.close();
      databaseClosed = true;

      final restored = AppDatabase(NativeDatabase(snapshotFile));
      addTearDown(restored.close);
      final restoredAuthentication = DriftAuthenticationRepository(
        restored,
        hasher,
        clock: () => now,
      );
      expect(
        (await restoredAuthentication.authenticate(
          username: 'owner',
          password: 'old-password',
        )).status,
        AuthenticationStatus.success,
      );
      final restoredRecovery = DriftPasswordRecoveryRepository(
        restored,
        clock: () => now,
      );
      final staleChallenge = await restoredRecovery.getCurrentChallenge(
        challenge.recoveryRequestId,
      );
      expect(staleChallenge, isNotNull);
      final before = await restored.select(restored.appUsers).getSingle();
      final offlineService = HttpPasswordRecoveryService(
        configuration: recoveryTestConfiguration(signer),
        licenseRepository: DriftLicenseRepository(restored),
        deviceIdentityService: const FixedDeviceIdentityService(
          recoveryTestDevice,
        ),
        recoveryRepository: restoredRecovery,
        passwordHasher: hasher,
        transport: RecoveryTestTransport.offline(),
        clock: () => now,
      );
      await expectLater(
        offlineService.redeemAndReset(
          challenge: staleChallenge!,
          authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
          newPassword: 'another-password',
          confirmedPassword: 'another-password',
        ),
        throwsA(
          isA<PasswordRecoveryException>().having(
            (error) => error.failure,
            'failure',
            PasswordRecoveryFailure.newRequestRequired,
          ),
        ),
      );
      final after = await restored.select(restored.appUsers).getSingle();
      expect(after.passwordHash, before.passwordHash);
    },
  );
}

LicenseRecord _license(DateTime now) => LicenseRecord(
  licenseIdentifier: recoveryTestLicence,
  status: LicenseStatus.active,
  registeredDeviceIdentifier: recoveryTestDevice,
  registeredMobileNumber: '',
  activationDate: now.subtract(const Duration(days: 1)),
  lastValidationDate: now,
  offlineValidUntil: now.add(const Duration(days: 7)),
  tokenVersion: 1,
);
