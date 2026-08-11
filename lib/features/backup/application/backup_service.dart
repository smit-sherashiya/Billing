import 'dart:io';

import 'package:crypto/crypto.dart';

import '../../../app/app_metadata.dart';
import '../data/local_backup_store.dart';
import '../data/sqlite_snapshot_service.dart';
import '../domain/backup_models.dart';
import '../domain/backup_platform_service.dart';
import 'backup_operation_gate.dart';

class BackupService {
  BackupService({
    required this.snapshotService,
    required this.store,
    required this.gate,
    required this.platformService,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final SqliteSnapshotService snapshotService;
  final LocalBackupStore store;
  final BackupOperationGate gate;
  final BackupPlatformService platformService;
  final DateTime Function() _clock;

  Future<List<BackupRestorePoint>> listRestorePoints() =>
      store.listRestorePoints();

  Future<BackupRestorePoint?> latestSuccessfulBackup() async {
    final points = await listRestorePoints();
    return points.where((point) => point.canRestore).firstOrNull;
  }

  Future<BackupCreationResult?> createAutomaticIfEligible() {
    return gate.run(() async {
      final now = _clock().toUtc();
      final points = await listRestorePoints();
      final alreadyCreated = points.any(
        (point) =>
            point.canRestore &&
            point.manifest!.type == BackupType.automatic &&
            indiaDateKey(point.manifest!.createdAtUtc) == indiaDateKey(now),
      );
      if (alreadyCreated) return null;
      return createWithinGate(BackupType.automatic);
    });
  }

  Future<BackupCreationResult> create(BackupType type) =>
      gate.run(() => createWithinGate(type));

  Future<BackupCreationResult> createWithinGate(
    BackupType type, {
    Set<String> protectedPackagePaths = const {},
  }) async {
    await store.cleanupTemporaryFiles();
    final createdAt = _clock().toUtc();
    final snapshot = await store.temporaryFile('snapshot');
    final partial = await store.temporaryFile('partial');
    File? finalPackage;
    try {
      await snapshotService.createSnapshot(snapshot);
      final sqlite = store.validateSqlite(snapshot);
      if (!sqlite.valid) {
        throw const BackupValidationException(
          'The SQLite snapshot failed integrity validation.',
        );
      }
      final checksum = await sha256.bind(snapshot.openRead()).first;
      final manifest = BackupManifest(
        formatVersion: BackupManifest.currentFormatVersion,
        schemaVersion: sqlite.schemaVersion,
        applicationVersion: AppMetadata.version,
        createdAtUtc: createdAt,
        type: type,
        databaseSizeBytes: await snapshot.length(),
        databaseSha256: checksum.toString(),
      );
      await store.writePackage(
        destination: partial,
        snapshot: snapshot,
        manifest: manifest,
      );
      final partialValidation = await store.validatePackage(partial);
      if (!partialValidation.canRestore) {
        throw BackupValidationException(
          partialValidation.validationMessage ??
              'The completed backup package could not be reopened.',
        );
      }
      finalPackage = await store.finalPackageFile(type, createdAt);
      await platformService.setCriticalWrite(true);
      try {
        await partial.rename(finalPackage.path);
      } finally {
        await platformService.setCriticalWrite(false);
      }
      final validation = await store.validatePackage(finalPackage);
      if (!validation.canRestore) {
        if (await store.isManagedPackage(finalPackage) &&
            await finalPackage.exists()) {
          await finalPackage.delete();
        }
        throw BackupValidationException(
          validation.validationMessage ??
              'The final backup package failed validation.',
        );
      }
      final warning = await store.pruneAfterSuccessfulBackup(
        protectedPackagePaths: protectedPackagePaths,
      );
      return BackupCreationResult(
        restorePoint: validation,
        retentionWarning: warning,
      );
    } finally {
      for (final temporary in [snapshot, partial]) {
        if (await temporary.exists()) {
          await temporary.delete();
        }
      }
    }
  }
}
