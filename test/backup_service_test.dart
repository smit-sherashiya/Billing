import 'dart:async';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:dreamt_billing/app/app_metadata.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/backup/application/backup_controller.dart';
import 'package:dreamt_billing/features/backup/application/backup_operation_gate.dart';
import 'package:dreamt_billing/features/backup/application/backup_service.dart';
import 'package:dreamt_billing/features/backup/data/local_backup_store.dart';
import 'package:dreamt_billing/features/backup/data/sqlite_snapshot_service.dart';
import 'package:dreamt_billing/features/backup/domain/backup_models.dart';
import 'package:dreamt_billing/features/backup/domain/backup_platform_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'helpers/backup_test_support.dart';

void main() {
  late _BackupHarness harness;

  setUp(() async {
    harness = await _BackupHarness.create();
  });

  tearDown(() => harness.dispose());

  test('automatic backup runs once per Asia Kolkata calendar day', () async {
    final first = await harness.service.createAutomaticIfEligible();
    final repeated = await harness.service.createAutomaticIfEligible();

    expect(first, isNotNull);
    expect(repeated, isNull);
    expect(
      (await harness.store.listRestorePoints()).where(
        (point) => point.canRestore,
      ),
      hasLength(1),
    );

    harness.now = harness.now.add(const Duration(days: 1));
    expect(await harness.service.createAutomaticIfEligible(), isNotNull);
  });

  test(
    'manual backup is created after today\'s automatic backup and discovered',
    () async {
      final automatic = await harness.service.createAutomaticIfEligible();
      final manual = await harness.service.create(BackupType.manual);

      expect(automatic, isNotNull);
      expect(manual.restorePoint.canRestore, isTrue);
      expect(manual.restorePoint.manifest!.type, BackupType.manual);
      final points = await harness.service.listRestorePoints();
      expect(points, hasLength(2));
      expect(
        points.map((point) => point.manifest!.type),
        containsAll([BackupType.automatic, BackupType.manual]),
      );
      expect(await harness.service.createAutomaticIfEligible(), isNull);
    },
  );

  test('manual backup contains only database and versioned manifest', () async {
    await harness.insertMarker('authoritative-row');
    final pdf = File(p.join(harness.root.path, 'Challan_1.pdf'));
    final excel = File(p.join(harness.root.path, 'Sales_Register.xlsx'));
    await pdf.writeAsString('not backup data');
    await excel.writeAsString('not backup data');

    final result = await harness.service.create(BackupType.manual);
    expect(
      p.basename(result.restorePoint.packagePath),
      startsWith(LocalBackupStore.managedPrefix),
    );
    final input = InputFileStream(result.restorePoint.packagePath);
    try {
      final archive = ZipDecoder().decodeStream(input);
      expect(
        archive.files.where((entry) => entry.isFile).map((entry) => entry.name),
        unorderedEquals(['database.sqlite', 'manifest.json']),
      );
    } finally {
      await input.close();
    }
    final manifest = result.restorePoint.manifest!;
    expect(manifest.formatVersion, 1);
    expect(manifest.applicationVersion, AppMetadata.version);
    expect(manifest.type, BackupType.manual);
    expect(manifest.schemaVersion, AppDatabase.currentSchemaVersion);
    expect(manifest.databaseSizeBytes, greaterThan(0));
    expect(manifest.databaseSha256, hasLength(64));
    expect(
      (await harness.service.listRestorePoints()).single.packagePath,
      result.restorePoint.packagePath,
    );

    final extracted = await harness.store.extractDatabase(result.restorePoint);
    final database = sqlite.sqlite3.open(
      extracted.path,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      expect(
        database
            .select(
              "SELECT setting_value FROM app_settings "
              "WHERE setting_key = 'marker'",
            )
            .single['setting_value'],
        'authoritative-row',
      );
    } finally {
      database.close();
      await extracted.delete();
    }
    expect(await pdf.readAsString(), 'not backup data');
    expect(await excel.readAsString(), 'not backup data');
  });

  test('live WAL-backed SQLite content is preserved consistently', () async {
    await harness.database.customStatement('PRAGMA wal_autocheckpoint = 0');
    await harness.insertMarker('written-in-wal');
    final result = await harness.service.create(BackupType.manual);
    final extracted = await harness.store.extractDatabase(result.restorePoint);
    final validation = harness.store.validateSqlite(extracted);

    expect(validation.valid, isTrue);
    expect(validation.schemaVersion, AppDatabase.currentSchemaVersion);
    final restored = sqlite.sqlite3.open(
      extracted.path,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      expect(
        restored
            .select(
              "SELECT setting_value FROM app_settings "
              "WHERE setting_key = 'marker'",
            )
            .single['setting_value'],
        'written-in-wal',
      );
    } finally {
      restored.close();
      await extracted.delete();
    }
  });

  test('corrupted and partial backups are rejected', () async {
    final valid = await harness.service.create(BackupType.manual);
    final source = File(valid.restorePoint.packagePath);
    final corrupted = File(
      p.join(
        (await harness.store.dailyDirectory).path,
        'Dreamt_Billing_Data_corrupt.dbbackup',
      ),
    );
    final bytes = await source.readAsBytes();
    await corrupted.writeAsBytes(bytes.sublist(0, bytes.length ~/ 2));
    final partial = await harness.store.temporaryFile('partial');
    await partial.writeAsString('interrupted');

    expect(
      (await harness.store.validatePackage(corrupted)).status,
      BackupValidationStatus.invalid,
    );
    expect(
      (await harness.store.listRestorePoints()).where(
        (point) => point.packagePath == partial.path,
      ),
      isEmpty,
    );
  });

  test('temporary cleanup removes only managed temporary files', () async {
    final managed = await harness.store.temporaryFile('partial');
    final unrelated = File(
      p.join((await harness.store.temporaryDirectory).path, 'keep-me.txt'),
    );
    await managed.writeAsString('partial');
    await unrelated.writeAsString('unrelated');

    await harness.store.cleanupTemporaryFiles();

    expect(await managed.exists(), isFalse);
    expect(await unrelated.exists(), isTrue);
  });

  test(
    '31st daily prunes only the oldest daily and preserves separate classes',
    () async {
      for (var index = 0; index < 30; index++) {
        harness.now = DateTime.utc(2026, 1, 1).add(Duration(days: index));
        await harness.service.create(BackupType.automatic);
      }
      final beforeFailure = (await harness.store.listRestorePoints())
          .where(
            (point) =>
                point.canRestore &&
                point.manifest!.type == BackupType.automatic,
          )
          .toList();
      expect(beforeFailure, hasLength(30));
      final oldestPath = beforeFailure.last.packagePath;
      harness.now = DateTime.utc(2026, 1, 31, 1);
      final manual = await harness.service.create(BackupType.manual);
      harness.now = DateTime.utc(2026, 1, 31, 2);
      final safety = await harness.service.create(BackupType.beforeRestore);
      final unrelated = File(
        p.join((await harness.store.dailyDirectory).path, 'client-note.txt'),
      );
      await unrelated.writeAsString('keep');
      final corrupt = File(
        p.join(
          (await harness.store.dailyDirectory).path,
          '${LocalBackupStore.managedPrefix}corrupt.dbbackup',
        ),
      );
      await corrupt.writeAsBytes([1, 2, 3, 4]);

      harness.now = DateTime.utc(2026, 2, 1);
      final failedService = harness.serviceWithPlatform(
        const _ThrowingPlatformService(),
      );
      await expectLater(
        failedService.create(BackupType.automatic),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        (await harness.store.listRestorePoints()).where(
          (point) =>
              point.canRestore && point.manifest!.type == BackupType.automatic,
        ),
        hasLength(30),
      );
      expect(await File(oldestPath).exists(), isTrue);

      await harness.service.create(BackupType.automatic);
      final after = await harness.store.listRestorePoints();
      expect(
        after.where(
          (point) =>
              point.canRestore && point.manifest!.type == BackupType.automatic,
        ),
        hasLength(30),
      );
      expect(await File(oldestPath).exists(), isFalse);
      expect(await File(manual.restorePoint.packagePath).exists(), isTrue);
      expect(await File(safety.restorePoint.packagePath).exists(), isTrue);
      expect(
        after.where((point) => point.manifest?.type == BackupType.manual),
        hasLength(1),
      );
      expect(
        after.where(
          (point) => point.manifest?.type == BackupType.beforeRestore,
        ),
        hasLength(1),
      );
      expect(await corrupt.exists(), isTrue);
      expect(await unrelated.readAsString(), 'keep');
    },
  );

  test('monthly retention keeps the latest automatic in 12 months', () async {
    final seeds = <BackupPackageSeed>[];
    for (var monthIndex = 0; monthIndex < 13; monthIndex++) {
      final month = DateTime.utc(2025, monthIndex + 1, 2, 12);
      for (var dayOffset = 0; dayOffset < 3; dayOffset++) {
        seeds.add((
          type: BackupType.automatic,
          createdAtUtc: month.add(Duration(days: dayOffset)),
        ));
      }
    }
    final created = await seedBackupPackages(
      database: harness.database,
      store: harness.store,
      packages: seeds,
    );
    final monthOne = created.take(3).toList();
    final monthTwo = created.skip(3).take(3).toList();

    expect(await harness.store.pruneAfterSuccessfulBackup(), isNull);

    final retained = (await harness.store.listRestorePoints())
        .where(
          (point) =>
              point.canRestore && point.manifest!.type == BackupType.automatic,
        )
        .toList();
    final retainedMonths = retained.map((point) {
      final india = indiaTime(point.manifest!.createdAtUtc);
      return '${india.year}-${india.month}';
    }).toSet();
    expect(retainedMonths, hasLength(12));
    expect(
      monthOne.every((point) => !File(point.packagePath).existsSync()),
      isTrue,
    );
    expect(File(monthTwo.last.packagePath).existsSync(), isTrue);
    expect(File(monthTwo.first.packagePath).existsSync(), isFalse);
    expect(retained, hasLength(32));
  });

  test(
    'retention delete failure keeps valid packages and returns a warning',
    () async {
      final store = LocalBackupStore(
        location: BackupStoreLocation(
          rootDirectory: () async =>
              Directory(p.join(harness.root.path, 'delete-failure-store')),
        ),
        retentionDeleter: (file) async {
          throw FileSystemException('Synthetic locked backup.', file.path);
        },
        clock: () => harness.now,
      );
      final created = await seedBackupPackages(
        database: harness.database,
        store: store,
        packages: List.generate(
          31,
          (index) => (
            type: BackupType.automatic,
            createdAtUtc: DateTime.utc(2026, 1, index + 1, 12),
          ),
        ),
      );

      final warning = await store.pruneAfterSuccessfulBackup();

      expect(
        warning,
        'The new backup is safe, but older backups could not be pruned.',
      );
      expect(
        created.every((point) => File(point.packagePath).existsSync()),
        isTrue,
      );
      expect(
        (await store.listRestorePoints()).where((point) => point.canRestore),
        hasLength(31),
      );
    },
  );

  test('repeated Backup Now clicks never run concurrently', () async {
    final platform = _BlockingPlatformService();
    final controller = BackupController(harness.serviceWithPlatform(platform));
    addTearDown(controller.dispose);
    final states = <BackupUiStatus>[controller.status];
    controller.addListener(() => states.add(controller.status));

    final first = controller.backupNow();
    await platform.entered.future;
    expect(controller.status, BackupUiStatus.running);
    final repeated = controller.backupNow();
    await repeated;
    platform.release.complete();
    await first;

    expect(platform.criticalEntries, 1);
    expect(states, [
      BackupUiStatus.idle,
      BackupUiStatus.running,
      BackupUiStatus.success,
    ]);
    expect(controller.lastSuccessfulBackupUtc, harness.now);
    expect(
      (await harness.store.listRestorePoints()).where(
        (point) => point.canRestore,
      ),
      hasLength(1),
    );
  });

  test(
    'failed Backup Now returns to an actionable state and can retry',
    () async {
      final platform = _FailOncePlatformService();
      final controller = BackupController(
        harness.serviceWithPlatform(platform),
      );
      addTearDown(controller.dispose);

      await controller.backupNow();
      expect(controller.status, BackupUiStatus.failure);
      expect(controller.running, isFalse);
      expect(controller.message, 'Backup could not be completed.');
      expect(await harness.service.listRestorePoints(), isEmpty);

      harness.now = harness.now.add(const Duration(seconds: 1));
      await controller.backupNow();
      expect(controller.status, BackupUiStatus.success);
      expect(controller.running, isFalse);
      expect(
        (await harness.service.listRestorePoints()).where(
          (point) => point.canRestore,
        ),
        hasLength(1),
      );
    },
  );

  test('backup failure never changes authoritative business data', () async {
    await harness.insertMarker('unchanged');
    final failedService = harness.serviceWithPlatform(
      const _ThrowingPlatformService(),
    );

    await expectLater(
      failedService.create(BackupType.manual),
      throwsA(isA<FileSystemException>()),
    );

    final row = await (harness.database.select(
      harness.database.appSettings,
    )..where((item) => item.settingKey.equals('marker'))).getSingle();
    expect(row.settingValue, 'unchanged');
    expect(
      (await harness.store.listRestorePoints()).where(
        (point) => point.canRestore,
      ),
      isEmpty,
    );
  });
}

class _BackupHarness {
  _BackupHarness._({
    required this.root,
    required this.database,
    required this.store,
    required this.gate,
    required this.service,
    required this.now,
  });

  final Directory root;
  final AppDatabase database;
  final LocalBackupStore store;
  final BackupOperationGate gate;
  late BackupService service;
  DateTime now;

  static Future<_BackupHarness> create() async {
    final root = await Directory.systemTemp.createTemp('dreamt_backup_test_');
    final databaseFile = File(p.join(root.path, 'working.sqlite'));
    final database = AppDatabase(NativeDatabase(databaseFile));
    await database.customSelect('SELECT 1').get();
    late _BackupHarness harness;
    final store = LocalBackupStore(
      location: BackupStoreLocation(
        rootDirectory: () async => Directory(p.join(root.path, 'backup-store')),
      ),
      clock: () => harness.now,
    );
    final gate = BackupOperationGate();
    harness = _BackupHarness._(
      root: root,
      database: database,
      store: store,
      gate: gate,
      service: BackupService(
        snapshotService: SqliteSnapshotService(database),
        store: store,
        gate: gate,
        platformService: const NoopBackupPlatformService(),
      ),
      now: DateTime.utc(2026, 7, 31, 13),
    );
    harness.service = harness.serviceWithPlatform(
      const NoopBackupPlatformService(),
    );
    return harness;
  }

  BackupService serviceWithPlatform(BackupPlatformService platform) {
    return BackupService(
      snapshotService: SqliteSnapshotService(database),
      store: store,
      gate: gate,
      platformService: platform,
      clock: () => now,
    );
  }

  Future<void> insertMarker(String value) {
    return database
        .into(database.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            settingKey: 'marker',
            settingValue: value,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }

  Future<void> dispose() async {
    await database.close();
    if (await root.exists()) await root.delete(recursive: true);
  }
}

class _ThrowingPlatformService implements BackupPlatformService {
  const _ThrowingPlatformService();

  @override
  Future<void> restartApplication() async {}

  @override
  Future<void> setCriticalWrite(bool critical) async {
    if (critical) {
      throw const FileSystemException('Synthetic final-write failure.');
    }
  }
}

class _BlockingPlatformService implements BackupPlatformService {
  final entered = Completer<void>();
  final release = Completer<void>();
  int criticalEntries = 0;

  @override
  Future<void> restartApplication() async {}

  @override
  Future<void> setCriticalWrite(bool critical) async {
    if (!critical) return;
    criticalEntries++;
    entered.complete();
    await release.future;
  }
}

class _FailOncePlatformService implements BackupPlatformService {
  var _failed = false;

  @override
  Future<void> restartApplication() async {}

  @override
  Future<void> setCriticalWrite(bool critical) async {
    if (critical && !_failed) {
      _failed = true;
      throw const FileSystemException('Synthetic first-write failure.');
    }
  }
}
