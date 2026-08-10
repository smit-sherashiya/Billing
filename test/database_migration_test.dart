import 'dart:convert';
import 'dart:io';

import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/broker_master/data/drift_broker_repository.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/challans/domain/challan.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'helpers/challan_test_data.dart';
import 'helpers/image_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_data.dart';

void main() {
  test(
    'schema version 8 creates all existing tables and recovery challenges',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      final rows = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
          )
          .get();
      final names = rows.map((row) => row.read<String>('name')).toSet();

      expect(database.schemaVersion, 8);
      expect(
        names,
        containsAll({
          'app_users',
          'licence_cache',
          'business_profile_versions',
          'app_settings',
          'audit_events',
          'parties',
          'brokers',
          'qualities',
          'financial_year_document_sequences',
          'challans',
          'challan_taka_lines',
          'challan_revisions',
          'generated_documents',
          'bills',
          'bill_revisions',
          'managed_assets',
          'user_profile_revisions',
          'password_recovery_challenges',
        }),
      );
    },
  );

  test('schema version 8 creates required lookup indexes', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final rows = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    final names = rows.map((row) => row.read<String>('name')).toSet();
    expect(
      names,
      containsAll({
        'parties_normalized_name_idx',
        'parties_gstin_idx',
        'parties_pan_idx',
        'parties_mobile_idx',
        'brokers_normalized_name_idx',
        'brokers_mobile_idx',
        'qualities_normalized_name_idx',
        'challans_financial_year_idx',
        'challans_party_idx',
        'challans_status_idx',
        'challans_number_idx',
        'challans_party_name_idx',
        'challan_taka_lines_challan_idx',
        'challan_revisions_challan_idx',
        'generated_documents_challan_idx',
        'bills_financial_year_idx',
        'bills_status_idx',
        'bills_number_idx',
        'bills_party_name_idx',
        'bill_revisions_bill_idx',
        'managed_assets_type_idx',
        'managed_assets_checksum_idx',
        'user_profile_revisions_user_idx',
      }),
    );
  });

  test('version 7 to 8 adds recovery metadata without changing data', () async {
    final temporary = await Directory.systemTemp.createTemp(
      'speedybill_recovery_migration_',
    );
    addTearDown(() async {
      if (await temporary.exists()) await temporary.delete(recursive: true);
    });
    final file = File('${temporary.path}${Platform.pathSeparator}v7.db');
    final builder = AppDatabase(NativeDatabase(file));
    final now = DateTime.utc(2026, 8, 9, 10);
    await builder
        .into(builder.appUsers)
        .insert(
          AppUsersCompanion.insert(
            username: 'owner',
            passwordHash: 'preserved-password-hash',
            failedLoginAttempts: const Value(3),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await builder
        .into(builder.licenceCache)
        .insert(
          LicenceCacheCompanion.insert(
            id: const Value(1),
            licenceIdentifier: 'SPBL-PRESERVED-LICENCE',
            status: 'active',
            registeredDeviceIdentifier: 'a' * 64,
            registeredMobileNumber: '',
            tokenVersion: const Value(4),
            updatedAt: now,
          ),
        );
    await builder.close();

    final raw = sqlite.sqlite3.open(file.path);
    raw.execute('DROP TABLE password_recovery_challenges');
    raw.execute('PRAGMA user_version = 7');
    raw.close();

    final migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    final user = await migrated.select(migrated.appUsers).getSingle();
    final licence = await migrated.select(migrated.licenceCache).getSingle();
    expect(user.passwordHash, 'preserved-password-hash');
    expect(user.failedLoginAttempts, 3);
    expect(licence.licenceIdentifier, 'SPBL-PRESERVED-LICENCE');
    expect(licence.tokenVersion, 4);
    final recoveryCount = await migrated
        .customSelect(
          'SELECT COUNT(*) AS count FROM password_recovery_challenges',
        )
        .getSingle();
    expect(recoveryCount.read<int>('count'), 0);
    final version = await migrated
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(version.read<int>('user_version'), 8);
  });

  test(
    'version 2 upgrades cumulatively and preserves Phase 1 and 2 data',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'dreamt_billing_migration_',
      );
      addTearDown(() async {
        if (await temporary.exists()) {
          await temporary.delete(recursive: true);
        }
      });
      final file = File(
        '${temporary.path}${Platform.pathSeparator}migration.db',
      );

      // Create the current shape, then remove only Phase 3 objects and mark it as
      // version 2. Phase 1 and Phase 2 tables are left exactly in place.
      final schemaBuilder = AppDatabase(NativeDatabase(file));
      await schemaBuilder.customSelect('SELECT 1').get();
      await schemaBuilder.close();

      final raw = sqlite.sqlite3.open(file.path);
      raw.execute('DROP TABLE bill_revisions');
      raw.execute('DROP TABLE bills');
      raw.execute('DROP TABLE user_profile_revisions');
      raw.execute('DROP TABLE managed_assets');
      raw.execute(
        'ALTER TABLE business_profile_versions DROP COLUMN logo_asset_id',
      );
      raw.execute('DROP TABLE generated_documents');
      raw.execute('DROP TABLE challan_revisions');
      raw.execute('DROP TABLE challan_taka_lines');
      raw.execute('DROP TABLE challans');
      raw.execute('DROP TABLE financial_year_document_sequences');
      raw.execute('DROP TABLE qualities');
      raw.execute('PRAGMA user_version = 2');
      final timestamp =
          DateTime.utc(2026, 7, 30).millisecondsSinceEpoch ~/ 1000;
      raw.execute(
        'INSERT INTO app_users '
        '(id, username, password_hash, failed_login_attempts, is_active, '
        'created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [1, 'owner', 'preserved-hash', 0, 1, timestamp, timestamp],
      );
      raw.execute(
        'INSERT INTO licence_cache '
        '(id, licence_identifier, status, registered_device_identifier, '
        'registered_mobile_number, activation_date, last_validation_date, '
        'updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          1,
          'preserved-licence',
          'active',
          'device-hash',
          '9876543210',
          timestamp,
          timestamp,
          timestamp,
        ],
      );
      raw.execute(
        'INSERT INTO business_profile_versions '
        '(id, version_number, effective_from, created_at, updated_at, is_active, '
        'is_draft, legal_business_name, display_name, address_line1, city, '
        'state, state_code, pin_code, mobile_number, gstin, pan, bank_name, '
        'account_holder_name, account_number, ifsc_code, branch, '
        'authorised_signatory_name, invoice_terms, default_financial_year) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, '
        '?, ?, ?, ?, ?)',
        [
          1,
          1,
          timestamp,
          timestamp,
          timestamp,
          1,
          0,
          'JAY TEX',
          'JAY TEX',
          '10 Textile Market',
          'Surat',
          'Gujarat',
          '24',
          '395002',
          '9876543210',
          '24ABCDE1234F1Z5',
          'ABCDE1234F',
          'Example Bank',
          'JAY TEX',
          '123456789012',
          'HDFC0001234',
          'Surat',
          'Signer',
          'Terms',
          '2026-27',
        ],
      );
      raw.execute(
        'INSERT INTO app_settings (setting_key, setting_value, updated_at) '
        'VALUES (?, ?, ?)',
        ['preserved-setting', 'preserved-value', timestamp],
      );
      raw.execute(
        'INSERT INTO audit_events '
        '(id, event_type, redacted_details, occurred_at) VALUES (?, ?, ?, ?)',
        [1, 'preserved_event', 'safe', timestamp],
      );
      raw.execute(
        'INSERT INTO parties '
        '(id, party_name, normalized_name, shipping_same_as_billing, '
        'gst_registered, is_active, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [1, 'Preserved Party', 'preservedparty', 1, 0, 1, timestamp, timestamp],
      );
      raw.execute(
        'INSERT INTO brokers '
        '(id, broker_name, normalized_name, is_active, created_at, updated_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [1, 'Preserved Broker', 'preservedbroker', 1, timestamp, timestamp],
      );
      raw.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      expect(
        (await migrated.select(migrated.parties).getSingle()).partyName,
        'Preserved Party',
      );
      expect(
        (await migrated.select(migrated.brokers).getSingle()).brokerName,
        'Preserved Broker',
      );
      expect(
        (await migrated.select(migrated.qualities).getSingle()).qualityName,
        'MOSS MELO JEQARD BORDAR',
      );
      expect(
        (await migrated.select(migrated.appUsers).getSingle()).username,
        'owner',
      );
      expect(
        (await migrated.select(migrated.licenceCache).getSingle())
            .licenceIdentifier,
        'preserved-licence',
      );
      expect(
        (await migrated.select(migrated.businessProfileVersions).getSingle())
            .legalBusinessName,
        'JAY TEX',
      );
      expect(
        (await migrated.select(migrated.appSettings).getSingle()).settingValue,
        'preserved-value',
      );
      expect(
        (await migrated.select(migrated.auditEvents).getSingle()).eventType,
        'preserved_event',
      );
      final version = await migrated
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 8);
      expect(
        (await migrated.select(migrated.userProfileRevisions).getSingle())
            .displayName,
        'owner',
      );
    },
  );

  test(
    'version 3 to version 4 migration preserves all Phase 1–3 data',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'dreamt_billing_v3_to_v4_',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final file = File(
        '${temporary.path}${Platform.pathSeparator}migration_v3.db',
      );
      final builder = AppDatabase(NativeDatabase(file));
      final profile = await DriftBusinessProfileRepository(
        builder,
      ).completeInitialSetup(validBusinessProfile());
      final party = await DriftPartyRepository(builder).add(validParty());
      final broker = await DriftBrokerRepository(builder).add(validBroker());
      final quality = (await DriftQualityRepository(builder).list()).single;
      final challanRepository = DriftChallanRepository(builder);
      final challan = await challanRepository.create(
        testChallanDraft(
          partyId: party.id,
          qualityId: quality.id,
          broker: BrokerSnapshot(
            brokerId: broker.id,
            brokerName: broker.details.brokerName,
          ),
          takaCount: 3,
        ),
        saveToken: 'migration-v3',
      );
      await challanRepository.recordGeneratedPdf(
        challanId: challan.id,
        revisionNumber: challan.currentRevision,
        filePath: 'preserved-challan.pdf',
        contentSha256: 'a' * 64,
      );
      await builder.close();

      final raw = sqlite.sqlite3.open(file.path);
      raw.execute('DROP TABLE bill_revisions');
      raw.execute('DROP TABLE bills');
      raw.execute('DROP TABLE user_profile_revisions');
      raw.execute('DROP TABLE managed_assets');
      raw.execute(
        'ALTER TABLE business_profile_versions DROP COLUMN logo_asset_id',
      );
      raw.execute('PRAGMA user_version = 3');
      raw.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      expect(
        (await migrated.select(migrated.businessProfileVersions).getSingle())
            .id,
        profile.id,
      );
      expect(
        (await migrated.select(migrated.parties).getSingle()).partyName,
        party.details.partyName,
      );
      expect(
        (await migrated.select(migrated.brokers).getSingle()).brokerName,
        broker.details.brokerName,
      );
      expect(
        (await migrated.select(migrated.qualities).getSingle()).qualityName,
        quality.details.qualityName,
      );
      expect(
        (await migrated.select(migrated.challans).getSingle()).documentNumber,
        challan.documentNumber,
      );
      expect(
        await migrated.select(migrated.challanTakaLines).get(),
        hasLength(3),
      );
      expect(
        await migrated.select(migrated.challanRevisions).get(),
        hasLength(1),
      );
      expect(
        await migrated.select(migrated.generatedDocuments).get(),
        hasLength(1),
      );
      expect(await migrated.select(migrated.bills).get(), isEmpty);
      final version = await migrated
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 8);
    },
  );

  test(
    'version 4 to version 5 preserves records and imports a legacy logo',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'dreamt_billing_v4_to_v5_',
      );
      addTearDown(() async {
        if (await temporary.exists()) await temporary.delete(recursive: true);
      });
      final file = File('${temporary.path}${Platform.pathSeparator}v4.db');
      final legacyLogo = File(
        '${temporary.path}${Platform.pathSeparator}legacy-logo.png',
      );
      final logoBytes = transparentPngBytes(width: 18, height: 9);
      await legacyLogo.writeAsBytes(logoBytes);

      final builder = AppDatabase(NativeDatabase(file));
      final now = DateTime.utc(2026, 8, 1);
      await builder
          .into(builder.appUsers)
          .insert(
            AppUsersCompanion.insert(
              username: 'owner',
              passwordHash: 'preserved-hash',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final profile = await DriftBusinessProfileRepository(
        builder,
      ).completeInitialSetup(validBusinessProfile(logoPath: legacyLogo.path));
      final party = await DriftPartyRepository(builder).add(validParty());
      final broker = await DriftBrokerRepository(builder).add(validBroker());
      final quality = (await DriftQualityRepository(builder).list()).single;
      final challans = DriftChallanRepository(builder);
      final challan = await challans.create(
        testChallanDraft(
          partyId: party.id,
          qualityId: quality.id,
          broker: BrokerSnapshot(
            brokerId: broker.id,
            brokerName: broker.details.brokerName,
          ),
          takaCount: 4,
        ),
        saveToken: 'migration-v4',
      );
      await challans.recordGeneratedPdf(
        challanId: challan.id,
        revisionNumber: challan.currentRevision,
        filePath: 'preserved-challan.pdf',
        contentSha256: 'a' * 64,
      );
      final bills = DriftBillRepository(builder);
      final draft = await bills.getOrCreateDraft(challan);
      await bills.finalise(
        draft.id,
        BillDraft(
          billDate: now,
          supplyDate: now,
          dueDays: 30,
          rate: ExactRate.parse('26.50'),
          placeOfSupplyState: 'Gujarat',
          placeOfSupplyStateCode: '24',
          remark: 'Preserved bill',
        ),
      );
      final expected = <String, int>{
        'profiles':
            (await builder.select(builder.businessProfileVersions).get())
                .length,
        'parties': (await builder.select(builder.parties).get()).length,
        'brokers': (await builder.select(builder.brokers).get()).length,
        'qualities': (await builder.select(builder.qualities).get()).length,
        'challans': (await builder.select(builder.challans).get()).length,
        'taka': (await builder.select(builder.challanTakaLines).get()).length,
        'challanRevisions':
            (await builder.select(builder.challanRevisions).get()).length,
        'documents':
            (await builder.select(builder.generatedDocuments).get()).length,
        'bills': (await builder.select(builder.bills).get()).length,
        'billRevisions':
            (await builder.select(builder.billRevisions).get()).length,
      };
      await builder.close();

      final raw = sqlite.sqlite3.open(file.path);
      raw.execute('DROP TABLE user_profile_revisions');
      raw.execute('DROP TABLE managed_assets');
      raw.execute(
        'ALTER TABLE business_profile_versions DROP COLUMN logo_asset_id',
      );
      raw.execute('PRAGMA user_version = 4');
      raw.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      Future<int> count(String table) async =>
          (await migrated
                  .customSelect('SELECT COUNT(*) AS count FROM $table')
                  .getSingle())
              .read<int>('count');
      expect(await count('business_profile_versions'), expected['profiles']);
      expect(await count('parties'), expected['parties']);
      expect(await count('brokers'), expected['brokers']);
      expect(await count('qualities'), expected['qualities']);
      expect(await count('challans'), expected['challans']);
      expect(await count('challan_taka_lines'), expected['taka']);
      expect(await count('challan_revisions'), expected['challanRevisions']);
      expect(await count('generated_documents'), expected['documents']);
      expect(await count('bills'), expected['bills']);
      expect(await count('bill_revisions'), expected['billRevisions']);
      final migratedProfile = await migrated
          .select(migrated.businessProfileVersions)
          .getSingle();
      expect(migratedProfile.id, profile.id);
      expect(migratedProfile.logoPath, legacyLogo.path);
      expect(migratedProfile.logoAssetId, isNotNull);
      final asset =
          await (migrated.select(migrated.managedAssets)
                ..where((row) => row.id.equals(migratedProfile.logoAssetId!)))
              .getSingle();
      expect(asset.imageBytes, logoBytes);
      expect(
        (await migrated.select(migrated.userProfileRevisions).getSingle())
            .displayName,
        'owner',
      );
      final version = await migrated
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 8);
    },
  );

  test(
    'version 5 upgrade preserves data and adds signed entitlement fields',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'dreamt_billing_v5_to_v6_',
      );
      addTearDown(() async {
        if (await temporary.exists()) {
          await temporary.delete(recursive: true);
        }
      });
      final file = File('${temporary.path}${Platform.pathSeparator}v5.db');
      final seed = AppDatabase(NativeDatabase(file));
      await seed.ensureDefaultQualitySeeded();
      final qualityCountBefore =
          (await seed.select(seed.qualities).get()).length;
      await seed.close();

      final raw = sqlite.sqlite3.open(file.path);
      final timestamp = DateTime.utc(2026, 8, 1).millisecondsSinceEpoch ~/ 1000;
      raw.execute('DROP TABLE licence_cache');
      raw.execute('''
        CREATE TABLE licence_cache (
          id INTEGER NOT NULL PRIMARY KEY,
          licence_identifier TEXT NOT NULL,
          status TEXT NOT NULL,
          registered_device_identifier TEXT NOT NULL,
          registered_mobile_number TEXT NOT NULL,
          activation_date INTEGER,
          last_validation_date INTEGER,
          last_error_code TEXT,
          updated_at INTEGER NOT NULL
        )
      ''');
      raw.execute(
        'INSERT INTO licence_cache '
        '(id, licence_identifier, status, registered_device_identifier, '
        'registered_mobile_number, activation_date, last_validation_date, '
        'updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          1,
          'SPBL-PRESERVED-LICENCE',
          'active',
          'preserved-device-hash',
          '',
          timestamp,
          timestamp,
          timestamp,
        ],
      );
      raw.execute('PRAGMA user_version = 5');
      raw.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      final cached = await migrated.select(migrated.licenceCache).getSingle();
      expect(cached.licenceIdentifier, 'SPBL-PRESERVED-LICENCE');
      expect(cached.registeredDeviceIdentifier, 'preserved-device-hash');
      expect(cached.signedPayload, isNull);
      expect(cached.signedSignature, isNull);
      expect(cached.signingKeyId, isNull);
      expect(cached.offlineValidUntil, isNull);
      expect(cached.lastTrustedServerTime, isNull);
      expect(cached.lastAcceptedLocalTime, isNull);
      expect(cached.tokenVersion, isNull);
      expect(cached.minimumSupportedAppVersion, isNull);
      expect(cached.tokenId, isNull);
      expect(
        (await migrated.select(migrated.qualities).get()).length,
        qualityCountBefore,
      );
      expect(migrated.schemaVersion, 8);
    },
  );

  test(
    'version 6 adds declaration and preserves legacy Challan data and snapshots',
    () async {
      final temporary = await Directory.systemTemp.createTemp(
        'dreamt_billing_v6_to_v7_',
      );
      addTearDown(() async {
        if (await temporary.exists()) {
          await temporary.delete(recursive: true);
        }
      });
      final file = File('${temporary.path}${Platform.pathSeparator}v6.db');
      final seed = AppDatabase(NativeDatabase(file));
      final party = await DriftPartyRepository(seed).add(validParty());
      final quality = (await DriftQualityRepository(seed).list()).single;
      final saved = await DriftChallanRepository(seed).create(
        testChallanDraft(
          partyId: party.id,
          qualityId: quality.id,
          declaration: null,
          remarks: 'Legacy remark stays independent',
        ),
        saveToken: 'legacy-declaration',
      );
      final takaBefore = await seed.select(seed.challanTakaLines).get();
      await seed.close();

      final raw = sqlite.sqlite3.open(file.path);
      final revisionRows = raw.select(
        'SELECT id, snapshot_json FROM challan_revisions',
      );
      for (final revision in revisionRows) {
        final snapshot =
            (jsonDecode(revision['snapshot_json'] as String) as Map)
                .cast<String, Object?>()
              ..remove('declaration');
        raw.execute(
          'UPDATE challan_revisions SET snapshot_json = ? WHERE id = ?',
          [jsonEncode(snapshot), revision['id']],
        );
      }
      raw.execute('ALTER TABLE challans DROP COLUMN declaration');
      raw.execute('PRAGMA user_version = 6');
      raw.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      final row = await migrated.select(migrated.challans).getSingle();
      final reloaded = await DriftChallanRepository(migrated).getById(saved.id);
      final revisions = await migrated.select(migrated.challanRevisions).get();
      final revisionSnapshot = jsonDecode(revisions.single.snapshotJson);

      expect(migrated.schemaVersion, 8);
      expect(row.documentNumber, saved.documentNumber);
      expect(row.remarks, 'Legacy remark stays independent');
      expect(row.declaration, defaultChallanDeclaration);
      expect(reloaded!.declaration, defaultChallanDeclaration);
      expect(reloaded.remarks, 'Legacy remark stays independent');
      expect(
        await migrated.select(migrated.challanTakaLines).get(),
        hasLength(takaBefore.length),
      );
      expect(revisionSnapshot['declaration'], defaultChallanDeclaration);
      expect(revisionSnapshot['remarks'], 'Legacy remark stays independent');
    },
  );
}
