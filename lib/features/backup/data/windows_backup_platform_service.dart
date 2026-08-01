import 'package:flutter/services.dart';

import '../domain/backup_platform_service.dart';

class WindowsBackupPlatformService implements BackupPlatformService {
  const WindowsBackupPlatformService();

  static const _channel = MethodChannel('dreamt_billing/backup_guard');

  @override
  Future<void> setCriticalWrite(bool critical) async {
    try {
      await _channel.invokeMethod<void>('setCriticalWrite', critical);
    } on MissingPluginException {
      // Unit/widget tests do not host the native Windows runner. Backup file
      // replacement remains atomic even when the close guard is unavailable.
    }
  }

  @override
  Future<void> restartApplication() =>
      _channel.invokeMethod<void>('restartApplication');
}
