import '../domain/backup_models.dart';

class BackupOperationGate {
  bool _busy = false;

  bool get busy => _busy;

  Future<T> run<T>(Future<T> Function() operation) async {
    if (_busy) {
      throw const BackupBusyException();
    }
    _busy = true;
    try {
      return await operation();
    } finally {
      _busy = false;
    }
  }
}
