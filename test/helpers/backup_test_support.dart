import 'package:crypto/crypto.dart';
import 'package:dreamt_billing/app/app_metadata.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/features/backup/data/local_backup_store.dart';
import 'package:dreamt_billing/features/backup/data/sqlite_snapshot_service.dart';
import 'package:dreamt_billing/features/backup/domain/backup_models.dart';

typedef BackupPackageSeed = ({BackupType type, DateTime createdAtUtc});

Future<List<BackupRestorePoint>> seedBackupPackages({
  required AppDatabase database,
  required LocalBackupStore store,
  required Iterable<BackupPackageSeed> packages,
}) async {
  final snapshot = await store.temporaryFile('snapshot');
  try {
    await SqliteSnapshotService(database).createSnapshot(snapshot);
    final sqlite = store.validateSqlite(snapshot);
    if (!sqlite.valid) {
      throw StateError('The retention-test snapshot is invalid.');
    }
    final checksum = await sha256.bind(snapshot.openRead()).first;
    final points = <BackupRestorePoint>[];
    for (final package in packages) {
      final manifest = BackupManifest(
        formatVersion: BackupManifest.currentFormatVersion,
        schemaVersion: sqlite.schemaVersion,
        applicationVersion: AppMetadata.version,
        createdAtUtc: package.createdAtUtc,
        type: package.type,
        databaseSizeBytes: await snapshot.length(),
        databaseSha256: checksum.toString(),
      );
      final partial = await store.temporaryFile('partial');
      await store.writePackage(
        destination: partial,
        snapshot: snapshot,
        manifest: manifest,
      );
      final destination = await store.finalPackageFile(
        package.type,
        package.createdAtUtc,
      );
      await partial.rename(destination.path);
      final point = await store.validatePackage(destination);
      if (!point.canRestore) {
        throw StateError('A retention-test package failed validation.');
      }
      points.add(point);
    }
    return points;
  } finally {
    if (await snapshot.exists()) await snapshot.delete();
  }
}
