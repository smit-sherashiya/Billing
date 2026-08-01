import 'package:flutter/foundation.dart';

import '../domain/backup_models.dart';
import 'backup_service.dart';

class BackupController extends ChangeNotifier {
  BackupController(this._service);

  final BackupService _service;

  BackupUiStatus status = BackupUiStatus.idle;
  DateTime? lastSuccessfulBackupUtc;
  String? message;
  bool _initialized = false;

  bool get running => status == BackupUiStatus.running;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final latest = await _service.latestSuccessfulBackup();
      lastSuccessfulBackupUtc = latest?.manifest?.createdAtUtc;
      notifyListeners();
    } on Object {
      status = BackupUiStatus.failure;
      message = 'Backup status could not be checked.';
      notifyListeners();
    }
  }

  Future<void> runAutomaticIfEligible() async {
    if (running) return;
    await _run(() => _service.createAutomaticIfEligible());
  }

  Future<void> backupNow() async {
    if (running) return;
    await _run(() => _service.create(BackupType.manual));
  }

  Future<void> _run(Future<BackupCreationResult?> Function() operation) async {
    status = BackupUiStatus.running;
    message = null;
    notifyListeners();
    try {
      final result = await operation();
      if (result == null) {
        final latest = await _service.latestSuccessfulBackup();
        lastSuccessfulBackupUtc = latest?.manifest?.createdAtUtc;
        status = BackupUiStatus.idle;
      } else {
        lastSuccessfulBackupUtc = result.restorePoint.manifest!.createdAtUtc;
        status = BackupUiStatus.success;
        message = result.retentionWarning;
      }
    } on Object {
      status = BackupUiStatus.failure;
      message = 'Backup could not be completed.';
    }
    notifyListeners();
  }
}
