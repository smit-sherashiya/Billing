import 'dart:typed_data';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/authentication/data/drift_password_recovery_repository.dart';
import 'package:dreamt_billing/features/authentication/data/http_password_recovery_service.dart';
import 'package:dreamt_billing/features/authentication/domain/authentication_models.dart';
import 'package:dreamt_billing/features/authentication/domain/password_recovery_models.dart';
import 'package:dreamt_billing/features/authentication/domain/username_binding.dart';
import 'package:dreamt_billing/features/licensing/data/drift_license_repository.dart';
import 'package:dreamt_billing/features/licensing/data/license_client_configuration.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/password_recovery_test_support.dart';

void main() {
  late AppDatabase database;
  late DriftAuthenticationRepository authentication;
  late DriftPasswordRecoveryRepository recoveryRepository;
  late DriftLicenseRepository licenseRepository;
  late Pbkdf2PasswordHasher hasher;
  late RecoveryTestSigner signer;
  late DateTime now;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 8, 9, 10);
    hasher = Pbkdf2PasswordHasher(iterations: 100000);
    authentication = DriftAuthenticationRepository(
      database,
      hasher,
      clock: () => now,
    );
    recoveryRepository = DriftPasswordRecoveryRepository(
      database,
      clock: () => now,
    );
    licenseRepository = DriftLicenseRepository(database);
    signer = RecoveryTestSigner();
    await authentication.provisionInitialUser(
      username: 'Owner',
      password: 'old-password',
    );
    await licenseRepository.save(_licenseRecord(now));
  });

  tearDown(() => database.close());

  HttpPasswordRecoveryService serviceFor(
    RecoveryTestTransport transport, {
    Uint8List Function(int)? randomBytes,
  }) => HttpPasswordRecoveryService(
    configuration: recoveryTestConfiguration(signer),
    licenseRepository: licenseRepository,
    deviceIdentityService: const FixedDeviceIdentityService(recoveryTestDevice),
    recoveryRepository: recoveryRepository,
    passwordHasher: hasher,
    transport: transport,
    clock: () => now,
    randomBytes: randomBytes ?? (length) => Uint8List(length),
  );

  Future<PasswordRecoveryChallenge> createStoredChallenge() async {
    final user = await recoveryRepository.findActiveUser('owner');
    final challenge = PasswordRecoveryChallenge(
      recoveryRequestId: 'recovery_${'c' * 24}',
      supportReference: 'RCV-CHALLENGE',
      userId: user!.id,
      normalizedUsername: 'owner',
      usernameBinding: PasswordRecoveryUsernameBinding.compute('owner'),
      requestNonce: 'n' * 43,
      licenceIdentifier: recoveryTestLicence,
      licenceTokenVersion: 1,
      applicationVersion: '1.0.0+1',
      requestExpiresAt: now.add(const Duration(hours: 24)),
      createdAt: now.subtract(const Duration(minutes: 1)),
    );
    await recoveryRepository.replaceCurrentChallenge(challenge);
    return challenge;
  }

  test(
    'request uses exact R1 shape, 32-byte nonce and no plaintext username',
    () async {
      int? requestedRandomBytes;
      final transport = RecoveryTestTransport((body, uri) {
        expect(uri.path, '/v1/password-recovery/requests');
        expect(body.keys.toSet(), {
          'protocol_version',
          'product_id',
          'licence_id',
          'device_hash',
          'username_binding',
          'application_version',
          'request_nonce',
        });
        expect(body.containsKey('username'), isFalse);
        expect(body.containsKey('password'), isFalse);
        expect(
          body['username_binding'],
          PasswordRecoveryUsernameBinding.compute('owner'),
        );
        expect(body['request_nonce'], hasLength(43));
        return recoveryJsonResponse(201, {
          'recovery_request_id': 'recovery_${'r' * 24}',
          'support_reference': 'RCV-ABCDEFGH',
          'request_expires_at': now
              .add(const Duration(hours: 24))
              .toIso8601String(),
        });
      });
      final service = serviceFor(
        transport,
        randomBytes: (length) {
          requestedRandomBytes = length;
          return Uint8List.fromList(
            List<int>.generate(length, (index) => index),
          );
        },
      );

      final challenge = await service.createRequest(username: ' OWNER ');

      expect(requestedRandomBytes, 32);
      expect(challenge.normalizedUsername, 'owner');
      expect(challenge.supportReference, 'RCV-ABCDEFGH');
      final stored = await recoveryRepository.getCurrentChallenge(
        challenge.recoveryRequestId,
      );
      expect(stored?.requestNonce, challenge.requestNonce);
      final columns = await database
          .customSelect("PRAGMA table_info('password_recovery_challenges')")
          .get();
      final names = columns.map((row) => row.read<String>('name')).toSet();
      expect(names, isNot(contains('authorization_code')));
      expect(names, isNot(contains('recovery_grant')));
      expect(names, isNot(contains('password_hash')));
    },
  );

  test('request is online-only and never uses licence offline grace', () async {
    final transport = RecoveryTestTransport.offline();
    final service = serviceFor(transport);

    await expectLater(
      service.createRequest(username: 'owner'),
      throwsA(
        isA<PasswordRecoveryException>().having(
          (error) => error.failure,
          'failure',
          PasswordRecoveryFailure.internetRequired,
        ),
      ),
    );
    expect(transport.bodies, hasLength(1));
    expect((await licenseRepository.getCached())?.offlineValidUntil, isNotNull);
  });

  test(
    'recovery refuses insecure HTTP even when a test config allows it',
    () async {
      final transport = RecoveryTestTransport(
        (_, _) => throw StateError('insecure request must not be sent'),
      );
      final insecureConfiguration = LicenseClientConfiguration(
        apiBaseUri: Uri.parse('http://localhost:8787'),
        productId: 'speedybill',
        publicKeysById: {recoveryTestKeyId: signer.publicJwk},
        primaryKeyId: recoveryTestKeyId,
        applicationVersion: '1.0.0+1',
        allowInsecureHttp: true,
      );
      expect(insecureConfiguration.isConfigured, isTrue);
      final service = HttpPasswordRecoveryService(
        configuration: insecureConfiguration,
        licenseRepository: licenseRepository,
        deviceIdentityService: const FixedDeviceIdentityService(
          recoveryTestDevice,
        ),
        recoveryRepository: recoveryRepository,
        passwordHasher: hasher,
        transport: transport,
        clock: () => now,
      );

      await expectLater(
        service.createRequest(username: 'owner'),
        throwsA(
          isA<PasswordRecoveryException>().having(
            (error) => error.failure,
            'failure',
            PasswordRecoveryFailure.verificationFailed,
          ),
        ),
      );
      expect(transport.bodies, isEmpty);
    },
  );

  test('unknown user and server/protocol failures are generic', () async {
    final serverFailure = serviceFor(
      RecoveryTestTransport(
        (_, _) => recoveryJsonResponse(404, {
          'error': 'recovery_unavailable',
          'message': 'internal detail must not surface',
          'request_id': 'req_test',
        }),
      ),
    );
    for (final invocation in <Future<void> Function()>[
      () async {
        await serverFailure.createRequest(username: 'owner');
      },
      () async {
        await serviceFor(
          RecoveryTestTransport(
            (_, _) => recoveryJsonResponse(201, {'bad': true}),
          ),
        ).createRequest(username: 'owner');
      },
      () async {
        await serviceFor(
          RecoveryTestTransport(
            (_, _) => throw StateError('network internals'),
          ),
        ).createRequest(username: 'missing-user');
      },
    ]) {
      await expectLater(
        invocation(),
        throwsA(isA<PasswordRecoveryException>()),
      );
    }
  });

  test(
    'seven characters and confirmation mismatch fail before redemption',
    () async {
      final challenge = await createStoredChallenge();
      final transport = RecoveryTestTransport(
        (_, _) => throw StateError('must not call'),
      );
      final service = serviceFor(transport);

      await expectLater(
        service.redeemAndReset(
          challenge: challenge,
          authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
          newPassword: '1234567',
          confirmedPassword: '1234567',
        ),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        service.redeemAndReset(
          challenge: challenge,
          authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
          newPassword: '12345678',
          confirmedPassword: '87654321',
        ),
        throwsA(isA<FormatException>()),
      );
      expect(transport.bodies, isEmpty);
    },
  );

  test(
    'discarding a local flow removes only pending challenge metadata',
    () async {
      final challenge = await createStoredChallenge();
      final before = await database.select(database.appUsers).getSingle();
      final service = serviceFor(RecoveryTestTransport.offline());

      await service.discardLocalChallenge(challenge);

      expect(
        await recoveryRepository.getCurrentChallenge(
          challenge.recoveryRequestId,
        ),
        isNull,
      );
      final after = await database.select(database.appUsers).getSingle();
      expect(after.passwordHash, before.passwordHash);
    },
  );

  test(
    'real-clock subsecond challenge survives Drift round-trip before redeem',
    () async {
      now = DateTime.utc(2026, 8, 9, 10, 0, 0, 274, 621);
      late PasswordRecoveryChallenge challenge;
      var redeemReached = false;
      final transport = RecoveryTestTransport((body, uri) {
        if (uri.path.endsWith('/requests')) {
          return recoveryJsonResponse(201, {
            'recovery_request_id': 'recovery_${'t' * 24}',
            'support_reference': 'RCV-TSTAMP22',
            'request_expires_at': now
                .add(const Duration(hours: 24))
                .toIso8601String(),
          });
        }
        redeemReached = true;
        return recoveryJsonResponse(
          200,
          signer.envelope(signer.claims(challenge, now)),
        );
      });
      final service = serviceFor(transport);

      challenge = await service.createRequest(username: 'owner');
      final stored = await recoveryRepository.getCurrentChallenge(
        challenge.recoveryRequestId,
      );
      expect(stored, isNotNull);
      expect(stored!.createdAt, isNot(challenge.createdAt));
      expect(stored.requestExpiresAt, isNot(challenge.requestExpiresAt));

      await service.redeemAndReset(
        challenge: challenge,
        authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
        newPassword: '12345678',
        confirmedPassword: '12345678',
      );

      expect(redeemReached, isTrue);
      expect(
        transport.uris.map((uri) => uri.path),
        contains('/v1/password-recovery/redeem'),
      );
    },
  );

  test(
    'successful redemption resets exactly one user and clears lockout',
    () async {
      late PasswordRecoveryChallenge challenge;
      final transport = RecoveryTestTransport((body, uri) {
        if (uri.path.endsWith('/requests')) {
          return recoveryJsonResponse(201, {
            'recovery_request_id': 'recovery_${'s' * 24}',
            'support_reference': 'RCV-SUCCESS2',
            'request_expires_at': now
                .add(const Duration(hours: 24))
                .toIso8601String(),
          });
        }
        expect(uri.path, '/v1/password-recovery/redeem');
        expect(body.keys.toSet(), {
          'protocol_version',
          'recovery_request_id',
          'product_id',
          'licence_id',
          'device_hash',
          'username_binding',
          'request_nonce',
          'application_version',
          'authorization_code',
        });
        expect(body.containsKey('new_password'), isFalse);
        expect(body.containsKey('password_hash'), isFalse);
        expect(body.containsKey('old_password'), isFalse);
        return recoveryJsonResponse(
          200,
          signer.envelope(signer.claims(challenge, now)),
        );
      });
      final service = serviceFor(transport);
      challenge = await service.createRequest(username: 'owner');
      final originalUser = await database.select(database.appUsers).getSingle();
      await (database.update(
        database.appUsers,
      )..where((row) => row.id.equals(originalUser.id))).write(
        AppUsersCompanion(
          failedLoginAttempts: const Value(4),
          lockedUntil: Value(now.add(const Duration(minutes: 5))),
        ),
      );

      await service.redeemAndReset(
        challenge: challenge,
        authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
        newPassword: '12345678',
        confirmedPassword: '12345678',
      );

      final recoveredUser = await database
          .select(database.appUsers)
          .getSingle();
      expect(recoveredUser.id, originalUser.id);
      expect(recoveredUser.username, originalUser.username);
      expect(recoveredUser.passwordHash, isNot(originalUser.passwordHash));
      expect(recoveredUser.passwordHash, isNot(contains('12345678')));
      expect(recoveredUser.failedLoginAttempts, 0);
      expect(recoveredUser.lockedUntil, isNull);
      expect(await database.select(database.appUsers).get(), hasLength(1));
      expect(
        (await authentication.authenticate(
          username: 'owner',
          password: 'old-password',
        )).status,
        AuthenticationStatus.invalidCredentials,
      );
      expect(
        (await authentication.authenticate(
          username: 'owner',
          password: '12345678',
        )).status,
        AuthenticationStatus.success,
      );
      final recoveryRow = await database
          .customSelect('SELECT * FROM password_recovery_challenges')
          .getSingle();
      expect(recoveryRow.read<String>('state'), 'completed');
      expect(recoveryRow.readNullable<int>('completed_at'), isNotNull);
      final audits = await database.select(database.auditEvents).get();
      final recoveredAudit = audits.singleWhere(
        (event) => event.eventType == 'login_password_recovered',
      );
      expect(recoveredAudit.actorUserId, originalUser.id);
      expect(
        recoveredAudit.redactedDetails,
        'credential reset through verified online recovery',
      );
      final persisted = recoveryRow.data.values.join('|');
      expect(persisted, isNot(contains('SBRC-ABCDE')));
      expect(persisted, isNot(contains('12345678')));
      expect(persisted, isNot(contains('recovery_grant_')));
    },
  );

  test(
    'redeem network uncertainty requires a fresh request and changes nothing',
    () async {
      final challenge = await createStoredChallenge();
      final before = await database.select(database.appUsers).getSingle();
      final service = serviceFor(RecoveryTestTransport.offline());

      await expectLater(
        service.redeemAndReset(
          challenge: challenge,
          authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
          newPassword: 'longer-password',
          confirmedPassword: 'longer-password',
        ),
        throwsA(
          isA<PasswordRecoveryException>().having(
            (error) => error.failure,
            'failure',
            PasswordRecoveryFailure.newRequestRequired,
          ),
        ),
      );
      final after = await database.select(database.appUsers).getSingle();
      expect(after.passwordHash, before.passwordHash);
    },
  );
}

LicenseRecord _licenseRecord(DateTime now) => LicenseRecord(
  licenseIdentifier: recoveryTestLicence,
  status: LicenseStatus.active,
  registeredDeviceIdentifier: recoveryTestDevice,
  registeredMobileNumber: '',
  activationDate: now.subtract(const Duration(days: 1)),
  lastValidationDate: now.subtract(const Duration(hours: 1)),
  offlineValidUntil: now.add(const Duration(days: 7)),
  tokenVersion: 1,
);
