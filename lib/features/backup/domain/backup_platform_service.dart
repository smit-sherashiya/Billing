abstract interface class BackupPlatformService {
  Future<void> setCriticalWrite(bool critical);

  Future<void> restartApplication();
}

class NoopBackupPlatformService implements BackupPlatformService {
  const NoopBackupPlatformService();

  @override
  Future<void> restartApplication() async {}

  @override
  Future<void> setCriticalWrite(bool critical) async {}
}
