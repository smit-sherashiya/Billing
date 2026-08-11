import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/database/database_lifecycle.dart';
import 'package:dreamt_billing/core/database/database_location.dart';
import 'package:dreamt_billing/core/security/password_hasher.dart';
import 'package:dreamt_billing/features/authentication/data/drift_authentication_repository.dart';
import 'package:dreamt_billing/features/backup/application/backup_operation_gate.dart';
import 'package:dreamt_billing/features/backup/application/backup_service.dart';
import 'package:dreamt_billing/features/backup/application/restore_service.dart';
import 'package:dreamt_billing/features/backup/data/local_backup_store.dart';
import 'package:dreamt_billing/features/backup/data/sqlite_snapshot_service.dart';
import 'package:dreamt_billing/features/backup/domain/backup_models.dart';
import 'package:dreamt_billing/features/backup/domain/backup_platform_service.dart';
import 'package:dreamt_billing/features/bills/data/drift_bill_repository.dart';
import 'package:dreamt_billing/features/bills/domain/bill.dart';
import 'package:dreamt_billing/features/bills/domain/bill_calculator.dart';
import 'package:dreamt_billing/features/broker_master/data/drift_broker_repository.dart';
import 'package:dreamt_billing/features/business_profile/data/drift_business_profile_repository.dart';
import 'package:dreamt_billing/features/challans/data/drift_challan_repository.dart';
import 'package:dreamt_billing/features/managed_assets/data/drift_managed_asset_repository.dart';
import 'package:dreamt_billing/features/managed_assets/domain/managed_asset.dart';
import 'package:dreamt_billing/features/party_master/data/drift_party_repository.dart';
import 'package:dreamt_billing/features/quality_master/data/drift_quality_repository.dart';
import 'package:dreamt_billing/features/user_profile/data/drift_user_profile_repository.dart';
import 'package:dreamt_billing/features/user_profile/domain/user_profile.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'helpers/challan_test_data.dart';
import 'helpers/backup_test_support.dart';
import 'helpers/image_test_data.dart';
import 'helpers/master_test_data.dart';
import 'helpers/test_data.dart';

void main() {
  test(
    'realistic database backs up, changes, restores and preserves all state',
    () async {
      final harness = await _RestoreHarness.create();
      addTearDown(harness.dispose);
      await harness.populateRealisticData();
      final before = await harness.state();
      final beforeRows = await harness.logicalState();
      final automatic = await harness.backups.create(BackupType.automatic);

      final pdf = File(p.join(harness.root.path, 'Documents', 'Challan_1.pdf'));
      final excel = File(
        p.join(harness.root.path, 'Exports', 'Sales_Register.xlsx'),
      );
      await pdf.parent.create(recursive: true);
      await excel.parent.create(recursive: true);
      await pdf.writeAsString('existing PDF');
      await excel.writeAsString('existing Excel');

      await DriftPartyRepository(harness.database).add(
        validParty(
          partyName: 'Post Backup Party',
          mobileNumber: '9988776655',
          gstRegistered: false,
          gstin: null,
          pan: null,
        ),
      );
      harness.now = harness.now.add(const Duration(hours: 1));
      await harness.backups.create(BackupType.manual);
      expect((await harness.state())['parties'], before['parties']! + 1);

      final result = await harness.restore.restore(
        restorePoint: automatic.restorePoint,
        userId: 1,
        password: 'current-password',
      );

      expect(result.success, isTrue);
      expect(result.requiresRestart, isTrue);
      expect(harness.lifecycle.isClosed, isTrue);
      expect(await harness.stateFromFile(), before);
      expect(await harness.logicalStateFromFile(), beforeRows);
      expect(
        await harness.stringFromFile(
          'SELECT registered_device_identifier AS value '
          'FROM licence_cache WHERE id = 1',
        ),
        'bound-device-A',
      );
      expect(
        await harness.stringFromFile(
          'SELECT password_hash AS value FROM app_users WHERE id = 1',
        ),
        'test-hash:current-password',
      );
      expect(await pdf.readAsString(), 'existing PDF');
      expect(await excel.readAsString(), 'existing Excel');
      final points = await harness.store.listRestorePoints();
      expect(
        points.any(
          (point) =>
              point.canRestore &&
              point.manifest!.type == BackupType.beforeRestore,
        ),
        isTrue,
      );
      expect(harness.platform.restartCalls, 0);
      await harness.restore.restartApplication();
      expect(harness.platform.restartCalls, 1);
    },
  );

  test(
    'restore requires current password before safety backup or closure',
    () async {
      final harness = await _RestoreHarness.create();
      addTearDown(harness.dispose);
      await harness.populateRealisticData();
      final backup = await harness.backups.create(BackupType.manual);
      final beforeCount = (await harness.store.listRestorePoints()).length;

      final result = await harness.restore.restore(
        restorePoint: backup.restorePoint,
        userId: 1,
        password: 'wrong-password',
      );

      expect(result.success, isFalse);
      expect(result.requiresRestart, isFalse);
      expect(harness.lifecycle.isClosed, isFalse);
      expect((await harness.store.listRestorePoints()), hasLength(beforeCount));
    },
  );

  test('failed replacement rolls back the exact original database', () async {
    final harness = await _RestoreHarness.create(
      faultInjector: const _ThrowAfterReplacement(),
    );
    addTearDown(harness.dispose);
    await harness.populateRealisticData();
    final earlier = await harness.backups.create(BackupType.manual);
    await DriftPartyRepository(harness.database).add(
      validParty(
        partyName: 'Must Survive Rollback',
        mobileNumber: '9988776655',
        gstRegistered: false,
        gstin: null,
        pan: null,
      ),
    );
    final current = await harness.state();

    final result = await harness.restore.restore(
      restorePoint: earlier.restorePoint,
      userId: 1,
      password: 'current-password',
    );

    expect(result.success, isFalse);
    expect(result.rolledBack, isTrue);
    expect(result.requiresRestart, isTrue);
    expect(await harness.stateFromFile(), current);
    expect(
      (await harness.store.listRestorePoints()).any(
        (point) => point.manifest?.type == BackupType.beforeRestore,
      ),
      isTrue,
    );
  });

  test(
    'selected old restore point survives safety-backup retention and restores',
    () async {
      final harness = await _RestoreHarness.create();
      addTearDown(harness.dispose);
      await harness.populateRealisticData();
      final selectedState = await harness.state();
      final seeded = await seedBackupPackages(
        database: harness.database,
        store: harness.store,
        packages: List.generate(
          31,
          (index) => (
            type: BackupType.automatic,
            createdAtUtc: DateTime.utc(2026, 1, index + 1, 12),
          ),
        ),
      );
      final selected = seeded.first;
      await DriftPartyRepository(harness.database).add(
        validParty(
          partyName: 'Must Be Removed By Restore',
          mobileNumber: '9988776655',
          gstRegistered: false,
          gstin: null,
          pan: null,
        ),
      );

      final result = await harness.restore.restore(
        restorePoint: selected,
        userId: 1,
        password: 'current-password',
      );

      expect(result.success, isTrue);
      expect(result.requiresRestart, isTrue);
      expect(await File(selected.packagePath).exists(), isTrue);
      expect(await harness.stateFromFile(), selectedState);
      final points = await harness.store.listRestorePoints();
      expect(
        points.where(
          (point) =>
              point.canRestore && point.manifest!.type == BackupType.automatic,
        ),
        hasLength(31),
      );
      expect(
        points.where(
          (point) =>
              point.canRestore &&
              point.manifest!.type == BackupType.beforeRestore,
        ),
        hasLength(1),
      );
    },
  );

  test(
    'future schema and corrupted restore points are rejected safely',
    () async {
      final harness = await _RestoreHarness.create();
      addTearDown(harness.dispose);
      await harness.populateRealisticData();
      final valid = await harness.backups.create(BackupType.manual);
      final future = await harness.futureSchemaPackage(valid.restorePoint);
      final corrupted = File(
        p.join(
          (await harness.store.dailyDirectory).path,
          'Dreamt_Billing_Data_corrupted.dbbackup',
        ),
      );
      await corrupted.writeAsBytes([1, 2, 3, 4]);

      expect(
        (await harness.store.validatePackage(future)).status,
        BackupValidationStatus.incompatible,
      );
      expect(
        (await harness.store.validatePackage(corrupted)).status,
        BackupValidationStatus.invalid,
      );
      final restoreResult = await harness.restore.restore(
        restorePoint: await harness.store.validatePackage(future),
        userId: 1,
        password: 'current-password',
      );
      expect(restoreResult.success, isFalse);
      expect(restoreResult.requiresRestart, isFalse);
      expect(harness.lifecycle.isClosed, isFalse);
    },
  );

  test(
    'unavailable selected restore file fails before safety backup',
    () async {
      final harness = await _RestoreHarness.create();
      addTearDown(harness.dispose);
      await harness.populateRealisticData();
      final selected = await harness.backups.create(BackupType.manual);
      await File(selected.restorePoint.packagePath).delete();

      final result = await harness.restore.restore(
        restorePoint: selected.restorePoint,
        userId: 1,
        password: 'current-password',
      );

      expect(result.success, isFalse);
      expect(result.requiresRestart, isFalse);
      expect(harness.lifecycle.isClosed, isFalse);
      expect(
        (await harness.store.listRestorePoints()).where(
          (point) => point.manifest?.type == BackupType.beforeRestore,
        ),
        isEmpty,
      );
    },
  );
}

class _RestoreHarness {
  _RestoreHarness._({
    required this.root,
    required this.database,
    required this.lifecycle,
    required this.store,
    required this.backups,
    required this.restore,
    required this.platform,
    required this.now,
  });

  final Directory root;
  final AppDatabase database;
  final DatabaseLifecycle lifecycle;
  final LocalBackupStore store;
  late BackupService backups;
  late RestoreService restore;
  final _RecordingPlatformService platform;
  DateTime now;

  static Future<_RestoreHarness> create({
    RestoreFaultInjector faultInjector = const NoRestoreFaultInjector(),
  }) async {
    final root = await Directory.systemTemp.createTemp('dreamt_restore_test_');
    final support = Directory(p.join(root.path, 'support'));
    final location = DatabaseLocationService(
      supportDirectory: () async => support,
    );
    final file = await location.getDatabaseFile();
    final database = AppDatabase(NativeDatabase(file));
    await database.customSelect('SELECT 1').get();
    final lifecycle = DatabaseLifecycle(location, database: database);
    final gate = BackupOperationGate();
    final platform = _RecordingPlatformService();
    late _RestoreHarness harness;
    final store = LocalBackupStore(
      location: BackupStoreLocation(
        rootDirectory: () async => Directory(p.join(root.path, 'backup-store')),
      ),
      clock: () => harness.now,
    );
    final authentication = DriftAuthenticationRepository(
      database,
      const _TestPasswordHasher(),
    );
    final backups = BackupService(
      snapshotService: SqliteSnapshotService(database),
      store: store,
      gate: gate,
      platformService: platform,
    );
    final restore = RestoreService(
      authenticationRepository: authentication,
      databaseLifecycle: lifecycle,
      backupService: backups,
      store: store,
      gate: gate,
      platformService: platform,
      faultInjector: faultInjector,
    );
    harness = _RestoreHarness._(
      root: root,
      database: database,
      lifecycle: lifecycle,
      store: store,
      backups: backups,
      restore: restore,
      platform: platform,
      now: DateTime.utc(2026, 7, 31, 13),
    );
    harness.backups = BackupService(
      snapshotService: SqliteSnapshotService(database),
      store: store,
      gate: gate,
      platformService: platform,
      clock: () => harness.now,
    );
    harness.restore = RestoreService(
      authenticationRepository: authentication,
      databaseLifecycle: lifecycle,
      backupService: harness.backups,
      store: store,
      gate: gate,
      platformService: platform,
      faultInjector: faultInjector,
      clock: () => harness.now,
    );
    return harness;
  }

  Future<void> populateRealisticData() async {
    final user = await DriftAuthenticationRepository(
      database,
      const _TestPasswordHasher(),
    ).provisionInitialUser(username: 'owner', password: 'current-password');
    final assets = DriftManagedAssetRepository(database);
    final companyLogo = await assets.importImageBytes(
      bytes: transparentPngBytes(width: 16, height: 8),
      originalFilename: 'jay-tex.png',
      type: ManagedAssetType.clientCompanyLogo,
    );
    final profilePhoto = await assets.importImageBytes(
      bytes: jpegBytes(width: 10, height: 10),
      originalFilename: 'operator.jpg',
      type: ManagedAssetType.userProfilePhoto,
    );
    await DriftUserProfileRepository(database).update(
      user.id,
      UserProfileData(
        displayName: 'Dreamt Operator',
        phoneNumber: '9876543210',
        email: 'operator@example.com',
        photoAssetId: profilePhoto.id,
      ),
    );
    await DriftBusinessProfileRepository(
      database,
    ).completeInitialSetup(validBusinessProfile(logoAssetId: companyLogo.id));
    final party = await DriftPartyRepository(database).add(validParty());
    await DriftBrokerRepository(database).add(validBroker());
    final quality = (await DriftQualityRepository(database).list()).single;
    final challans = DriftChallanRepository(database, clock: () => now);
    final bills = DriftBillRepository(database, clock: () => now);
    for (var index = 0; index < 3; index++) {
      final challan = await challans.create(
        testChallanDraft(
          partyId: party.id,
          qualityId: quality.id,
          takaCount: index + 1,
          remarks: 'Backup fixture $index',
        ),
        saveToken: 'backup-challan-$index',
      );
      final bill = await bills.getOrCreateDraft(challan);
      final draft = BillDraft(
        billDate: DateTime.utc(2026, 8, index + 1),
        supplyDate: DateTime.utc(2026, 8, index + 1),
        dueDays: 30,
        rate: ExactRate.parse('26.50'),
        placeOfSupplyState: 'Gujarat',
        placeOfSupplyStateCode: '24',
        remark: 'Bill fixture $index',
      );
      if (index == 0) {
        await bills.saveDraft(bill.id, draft);
      } else {
        final finalised = await bills.finalise(bill.id, draft);
        if (index == 1) {
          await bills.update(finalised.id, draft);
        } else {
          await bills.cancel(finalised.id, reason: 'Fixture cancellation');
        }
      }
    }
    await database
        .into(database.licenceCache)
        .insert(
          LicenceCacheCompanion.insert(
            id: const Value(1),
            licenceIdentifier: 'fixture-license',
            status: 'active',
            registeredDeviceIdentifier: 'bound-device-A',
            registeredMobileNumber: '9000000000',
            updatedAt: now,
          ),
        );
  }

  Future<Map<String, int>> state() async => {
    'profiles':
        (await database.select(database.businessProfileVersions).get()).length,
    'users': (await database.select(database.appUsers).get()).length,
    'parties': (await database.select(database.parties).get()).length,
    'brokers': (await database.select(database.brokers).get()).length,
    'qualities': (await database.select(database.qualities).get()).length,
    'challans': (await database.select(database.challans).get()).length,
    'takaLines':
        (await database.select(database.challanTakaLines).get()).length,
    'challanRevisions':
        (await database.select(database.challanRevisions).get()).length,
    'bills': (await database.select(database.bills).get()).length,
    'billRevisions':
        (await database.select(database.billRevisions).get()).length,
    'nextNumber':
        (await database.select(database.financialYearDocumentSequences).get())
            .single
            .nextNumber,
    'licences': (await database.select(database.licenceCache).get()).length,
    'managedAssets':
        (await database.select(database.managedAssets).get()).length,
    'userProfileRevisions':
        (await database.select(database.userProfileRevisions).get()).length,
  };

  Future<Map<String, int>> stateFromFile() async {
    final file = await lifecycle.getDatabaseFile();
    final restored = sqlite.sqlite3.open(
      file.path,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      int count(String table) =>
          restored
                  .select('SELECT COUNT(*) AS count FROM $table')
                  .single['count']
              as int;
      return {
        'profiles': count('business_profile_versions'),
        'users': count('app_users'),
        'parties': count('parties'),
        'brokers': count('brokers'),
        'qualities': count('qualities'),
        'challans': count('challans'),
        'takaLines': count('challan_taka_lines'),
        'challanRevisions': count('challan_revisions'),
        'bills': count('bills'),
        'billRevisions': count('bill_revisions'),
        'nextNumber':
            restored
                    .select(
                      'SELECT next_number FROM '
                      'financial_year_document_sequences',
                    )
                    .single['next_number']
                as int,
        'licences': count('licence_cache'),
        'managedAssets': count('managed_assets'),
        'userProfileRevisions': count('user_profile_revisions'),
      };
    } finally {
      restored.close();
    }
  }

  Future<String> stringFromFile(String query) async {
    final file = await lifecycle.getDatabaseFile();
    final restored = sqlite.sqlite3.open(
      file.path,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      return restored.select(query).single['value'] as String;
    } finally {
      restored.close();
    }
  }

  static const _authoritativeTables = <String, String>{
    'app_users': 'id',
    'licence_cache': 'id',
    'business_profile_versions': 'id',
    'app_settings': 'setting_key',
    'audit_events': 'id',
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
    'managed_assets': 'id',
    'user_profile_revisions': 'id',
  };

  Future<Map<String, List<List<Object?>>>> logicalState() async {
    final result = <String, List<List<Object?>>>{};
    for (final entry in _authoritativeTables.entries) {
      final rows = await database
          .customSelect('SELECT * FROM ${entry.key} ORDER BY ${entry.value}')
          .get();
      result[entry.key] = rows
          .map(
            (row) =>
                row.data.values.map(_comparableValue).toList(growable: false),
          )
          .toList(growable: false);
    }
    return result;
  }

  Future<Map<String, List<List<Object?>>>> logicalStateFromFile() async {
    final file = await lifecycle.getDatabaseFile();
    final restored = sqlite.sqlite3.open(
      file.path,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      final result = <String, List<List<Object?>>>{};
      for (final entry in _authoritativeTables.entries) {
        final rows = restored.select(
          'SELECT * FROM ${entry.key} ORDER BY ${entry.value}',
        );
        result[entry.key] = rows
            .map(
              (row) => row.values.map(_comparableValue).toList(growable: false),
            )
            .toList(growable: false);
      }
      return result;
    } finally {
      restored.close();
    }
  }

  Future<File> futureSchemaPackage(BackupRestorePoint source) async {
    final extracted = await store.extractDatabase(source);
    final checksum = await sha256.bind(extracted.openRead()).first;
    final manifest = BackupManifest(
      formatVersion: 1,
      schemaVersion: AppDatabase.currentSchemaVersion + 1,
      applicationVersion: '99.0.0',
      createdAtUtc: now,
      type: BackupType.manual,
      databaseSizeBytes: await extracted.length(),
      databaseSha256: checksum.toString(),
    );
    final partial = await store.temporaryFile('partial');
    await store.writePackage(
      destination: partial,
      snapshot: extracted,
      manifest: manifest,
    );
    final future = File(
      p.join(
        (await store.dailyDirectory).path,
        'Dreamt_Billing_Data_future.dbbackup',
      ),
    );
    await partial.rename(future.path);
    await extracted.delete();
    return future;
  }

  Future<void> dispose() async {
    await lifecycle.dispose();
    if (await root.exists()) await root.delete(recursive: true);
  }
}

Object? _comparableValue(Object? value) =>
    value is Uint8List ? sha256.convert(value).toString() : value;

class _TestPasswordHasher implements PasswordHasher {
  const _TestPasswordHasher();

  @override
  Future<String> hash(String password) async => 'test-hash:$password';

  @override
  Future<bool> verify(String password, String encodedHash) async =>
      encodedHash == 'test-hash:$password';
}

class _RecordingPlatformService implements BackupPlatformService {
  int restartCalls = 0;

  @override
  Future<void> restartApplication() async {
    restartCalls++;
  }

  @override
  Future<void> setCriticalWrite(bool critical) async {}
}

class _ThrowAfterReplacement implements RestoreFaultInjector {
  const _ThrowAfterReplacement();

  @override
  Future<void> afterDatabaseReplacement() async {
    throw const FileSystemException('Synthetic restore replacement failure.');
  }
}
