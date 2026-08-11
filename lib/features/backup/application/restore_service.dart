import 'dart:io';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_lifecycle.dart';
import '../../authentication/domain/authentication_repository.dart';
import '../data/local_backup_store.dart';
import '../domain/backup_models.dart';
import '../domain/backup_platform_service.dart';
import 'backup_operation_gate.dart';
import 'backup_service.dart';

abstract interface class RestoreFaultInjector {
  Future<void> afterDatabaseReplacement();
}

class NoRestoreFaultInjector implements RestoreFaultInjector {
  const NoRestoreFaultInjector();

  @override
  Future<void> afterDatabaseReplacement() async {}
}

class RestoreService {
  RestoreService({
    required this.authenticationRepository,
    required this.databaseLifecycle,
    required this.backupService,
    required this.store,
    required this.gate,
    required this.platformService,
    this.faultInjector = const NoRestoreFaultInjector(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AuthenticationRepository authenticationRepository;
  final DatabaseLifecycle databaseLifecycle;
  final BackupService backupService;
  final LocalBackupStore store;
  final BackupOperationGate gate;
  final BackupPlatformService platformService;
  final RestoreFaultInjector faultInjector;
  final DateTime Function() _clock;

  Future<bool> confirmPassword({
    required int userId,
    required String password,
  }) => authenticationRepository.confirmPassword(
    userId: userId,
    password: password,
  );

  Future<RestoreResult> restore({
    required BackupRestorePoint restorePoint,
    required int userId,
    required String password,
  }) {
    return gate.run(() async {
      final passwordConfirmed = await confirmPassword(
        userId: userId,
        password: password,
      );
      if (!passwordConfirmed) {
        return const RestoreResult(
          success: false,
          requiresRestart: false,
          message: 'Password confirmation failed.',
        );
      }
      final selectedPackage = File(restorePoint.packagePath);
      if (!await store.isManagedPackage(selectedPackage)) {
        return const RestoreResult(
          success: false,
          requiresRestart: false,
          message: 'The selected restore point is not managed by SpeedyBill.',
        );
      }
      final selected = await store.validatePackage(selectedPackage);
      if (!selected.canRestore) {
        return RestoreResult(
          success: false,
          requiresRestart: false,
          message:
              selected.validationMessage ??
              'The selected restore point is not valid.',
        );
      }
      if (selected.manifest!.schemaVersion > AppDatabase.currentSchemaVersion) {
        return const RestoreResult(
          success: false,
          requiresRestart: false,
          message:
              'This restore point belongs to a newer database version and '
              'cannot be restored safely.',
        );
      }

      await backupService.createWithinGate(
        BackupType.beforeRestore,
        protectedPackagePaths: {selected.packagePath},
      );
      final extracted = await store.extractDatabase(selected);
      final target = await databaseLifecycle.getDatabaseFile();
      final stamp = _clock().toUtc().microsecondsSinceEpoch;
      final staged = File('${target.path}.restore-new-$stamp');
      final original = File('${target.path}.restore-original-$stamp');
      final wal = File('${target.path}-wal');
      final shm = File('${target.path}-shm');
      final originalWal = File('${wal.path}.restore-original-$stamp');
      final originalShm = File('${shm.path}.restore-original-$stamp');
      var databaseClosed = false;
      var originalMoved = false;
      var walMoved = false;
      var shmMoved = false;
      try {
        await extracted.copy(staged.path);
        await staged.open(mode: FileMode.append).then((handle) async {
          await handle.flush();
          await handle.close();
        });
        final stagedValidation = store.validateSqlite(staged);
        if (!stagedValidation.valid ||
            stagedValidation.schemaVersion !=
                selected.manifest!.schemaVersion) {
          throw const BackupValidationException(
            'The staged restore database failed validation.',
          );
        }

        await databaseLifecycle.closeForRestore();
        databaseClosed = true;
        if (!await target.exists()) {
          throw FileSystemException(
            'The working database is unavailable for replacement.',
            target.path,
          );
        }

        await platformService.setCriticalWrite(true);
        try {
          await target.rename(original.path);
          originalMoved = true;
          if (await wal.exists()) {
            await wal.rename(originalWal.path);
            walMoved = true;
          }
          if (await shm.exists()) {
            await shm.rename(originalShm.path);
            shmMoved = true;
          }
          await staged.rename(target.path);
          await faultInjector.afterDatabaseReplacement();
          final restoredValidation = store.validateSqlite(target);
          if (!restoredValidation.valid ||
              restoredValidation.schemaVersion !=
                  selected.manifest!.schemaVersion) {
            throw const BackupValidationException(
              'The restored database failed final validation.',
            );
          }
        } on Object catch (error) {
          if (await target.exists()) {
            await target.delete();
          }
          if (originalMoved && await original.exists()) {
            await original.rename(target.path);
            originalMoved = false;
          }
          if (walMoved && await originalWal.exists()) {
            await originalWal.rename(wal.path);
            walMoved = false;
          }
          if (shmMoved && await originalShm.exists()) {
            await originalShm.rename(shm.path);
            shmMoved = false;
          }
          final rollback = store.validateSqlite(target);
          if (!rollback.valid) {
            throw StateError(
              'Restore failed and the original database could not be '
              'validated after rollback: $error',
            );
          }
          return const RestoreResult(
            success: false,
            rolledBack: true,
            requiresRestart: true,
            message:
                'Restore could not be completed. The original database was '
                'put back safely. Restart SpeedyBill to continue.',
          );
        } finally {
          await platformService.setCriticalWrite(false);
        }

        for (final oldFile in [original, originalWal, originalShm]) {
          if (await oldFile.exists()) {
            await oldFile.delete();
          }
        }
        return const RestoreResult(
          success: true,
          requiresRestart: true,
          message:
              'Data was restored successfully. Restart SpeedyBill and '
              'sign in again.',
        );
      } on Object {
        if (!databaseClosed) {
          return const RestoreResult(
            success: false,
            requiresRestart: false,
            message:
                'Restore could not be completed safely. The working database '
                'was not changed.',
          );
        }
        rethrow;
      } finally {
        for (final temporary in [extracted, staged]) {
          if (await temporary.exists()) {
            await temporary.delete();
          }
        }
      }
    });
  }

  Future<void> restartApplication() => platformService.restartApplication();
}
