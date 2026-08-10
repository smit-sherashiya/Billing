import 'dart:typed_data';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/core/services/device_identity_service.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/authentication/data/drift_password_recovery_repository.dart';
import 'package:dreamt_billing/features/authentication/data/http_password_recovery_service.dart';
import 'package:dreamt_billing/features/authentication/domain/password_recovery_models.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/broker_master/data/drift_broker_repository.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/licensing/data/drift_license_repository.dart';
import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/challan_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/password_recovery_test_support.dart';
import 'helpers/test_data.dart';

void main() {
  test(
    'recovery preserves profiles, masters, documents, revisions and licence',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final now = DateTime.utc(2026, 8, 9, 10);
      final hasher = Pbkdf2PasswordHasher(iterations: 100000);
      final authentication = DriftAuthenticationRepository(
        database,
        hasher,
        clock: () => now,
      );
      final user = await authentication.provisionInitialUser(
        username: 'owner',
        password: 'old-password',
      );
      await DriftBusinessProfileRepository(
        database,
      ).completeInitialSetup(validBusinessProfile());
      final party = await DriftPartyRepository(database).add(validParty());
      final broker = await DriftBrokerRepository(database).add(validBroker());
      final quality = (await DriftQualityRepository(database).list()).single;
      final challans = DriftChallanRepository(database, clock: () => now);
      var challan = await challans.create(
        testChallanDraft(
          partyId: party.id,
          qualityId: quality.id,
          broker: BrokerSnapshot(
            brokerId: broker.id,
            brokerName: broker.details.brokerName,
          ),
          takaCount: 3,
          remarks: 'Original challan',
        ),
        saveToken: 'recovery-preservation-challan',
      );
      challan = await challans.update(
        challan.id,
        testChallanDraft(
          partyId: party.id,
          qualityId: quality.id,
          broker: BrokerSnapshot(
            brokerId: broker.id,
            brokerName: broker.details.brokerName,
          ),
          takaCount: 4,
          remarks: 'Revised challan',
        ),
      );
      await challans.recordGeneratedPdf(
        challanId: challan.id,
        revisionNumber: challan.currentRevision,
        filePath: 'preserved-challan.pdf',
        contentSha256: 'c' * 64,
      );
      final bills = DriftBillRepository(database, clock: () => now);
      final billDraft = await bills.getOrCreateDraft(challan);
      final details = BillDraft(
        billDate: now,
        supplyDate: now,
        dueDays: 30,
        rate: ExactRate.parse('26.50'),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
        remark: 'Preserved bill',
      );
      final finalised = await bills.finalise(billDraft.id, details);
      await bills.update(finalised.id, details);
      await bills.recordGeneratedPdf(
        billId: finalised.id,
        challanId: challan.id,
        revisionNumber: finalised.currentRevision + 1,
        filePath: 'preserved-bill.pdf',
        contentSha256: 'b' * 64,
      );
      final licenceRepository = DriftLicenseRepository(database);
      await licenceRepository.save(
        LicenseRecord(
          licenseIdentifier: recoveryTestLicence,
          status: LicenseStatus.active,
          registeredDeviceIdentifier: recoveryTestDevice,
          registeredMobileNumber: '',
          activationDate: now.subtract(const Duration(days: 1)),
          lastValidationDate: now,
          offlineValidUntil: now.add(const Duration(days: 7)),
          tokenVersion: 1,
        ),
      );
      await database.customStatement(
        "INSERT INTO audit_events (event_type, redacted_details, occurred_at) "
        "VALUES ('preserved_audit', 'safe history', ?)",
        [now.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond],
      );

      final recoveryRepository = DriftPasswordRecoveryRepository(
        database,
        clock: () => now,
      );
      final signer = RecoveryTestSigner();
      late PasswordRecoveryChallenge challenge;
      final transport = RecoveryTestTransport((body, uri) {
        if (uri.path.endsWith('/requests')) {
          return recoveryJsonResponse(201, {
            'recovery_request_id': 'recovery_${'d' * 24}',
            'support_reference': 'RCV-DATASAFE',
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
        licenseRepository: licenceRepository,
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
      final before = await _businessState(database);
      final auditBefore = await database.select(database.auditEvents).get();

      await service.redeemAndReset(
        challenge: challenge,
        authorizationCode: 'SBRC-ABCDE-FGHJK-MNPQR-STUVW',
        newPassword: 'new-password',
        confirmedPassword: 'new-password',
      );

      expect(await _businessState(database), before);
      final users = await database.select(database.appUsers).get();
      expect(users, hasLength(1));
      expect(users.single.id, user.id);
      expect(users.single.username, 'owner');
      final auditAfter = await database.select(database.auditEvents).get();
      expect(auditAfter.length, auditBefore.length + 1);
      expect(
        auditAfter.take(auditBefore.length).map((event) => event.eventType),
        auditBefore.map((event) => event.eventType),
      );
      expect(auditAfter.last.eventType, 'login_password_recovered');
    },
  );
}

const _preservedTables = <String, String>{
  'user_profile_revisions': 'id',
  'business_profile_versions': 'id',
  'parties': 'id',
  'brokers': 'id',
  'qualities': 'id',
  'financial_year_document_sequences': 'financial_year',
  'challans': 'id',
  'challan_taka_lines': 'id',
  'challan_revisions': 'id',
  'generated_documents': 'id',
  'bills': 'id',
  'bill_revisions': 'id',
  'licence_cache': 'id',
};

Future<Map<String, List<Map<String, Object?>>>> _businessState(
  AppDatabase database,
) async {
  final result = <String, List<Map<String, Object?>>>{};
  for (final entry in _preservedTables.entries) {
    final rows = await database
        .customSelect('SELECT * FROM ${entry.key} ORDER BY ${entry.value}')
        .get();
    result[entry.key] = rows
        .map((row) => Map<String, Object?>.from(row.data))
        .toList(growable: false);
  }
  return result;
}
