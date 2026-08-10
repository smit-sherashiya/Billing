import 'package:flutter/foundation.dart';

import '../domain/backup_models.dart';
import 'backup_service.dart';
import 'restore_service.dart';

class RestoreController extends ChangeNotifier {
  RestoreController({
    required BackupService backupService,
    required RestoreService restoreService,
  }) : _backupService = backupService,
       _restoreService = restoreService;

  final BackupService _backupService;
  final RestoreService _restoreService;

  bool loading = false;
  bool restoring = false;
  bool _loaded = false;
  List<BackupRestorePoint> restorePoints = const [];
  RestoreResult? result;
  String? error;

  Future<void> load() => _load(force: false);

  Future<void> refresh() => _load(force: true);

  Future<void> _load({required bool force}) async {
    if ((!force && _loaded) || loading || restoring) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      restorePoints = await _backupService.listRestorePoints();
      _loaded = true;
    } on Object {
      error = 'Restore points could not be checked.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> confirmPassword({
    required int userId,
    required String password,
  }) => _restoreService.confirmPassword(userId: userId, password: password);

  Future<RestoreResult> restore({
    required BackupRestorePoint restorePoint,
    required int userId,
    required String password,
  }) async {
    if (restoring) {
      return const RestoreResult(
        success: false,
        requiresRestart: false,
        message: 'A restore is already running.',
      );
    }
    restoring = true;
    error = null;
    result = null;
    notifyListeners();
    try {
      result = await _restoreService.restore(
        restorePoint: restorePoint,
        userId: userId,
        password: password,
      );
      return result!;
    } on Object {
      result = const RestoreResult(
        success: false,
        requiresRestart: true,
        message:
            'Restore encountered a critical error. Close and restart '
            'SpeedyBill before continuing.',
      );
      return result!;
    } finally {
      restoring = false;
      notifyListeners();
    }
  }

  Future<void> restartApplication() => _restoreService.restartApplication();
}
