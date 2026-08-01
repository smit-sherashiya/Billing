import 'dart:io';

import 'app_database.dart';
import 'database_location.dart';

class DatabaseLifecycle {
  DatabaseLifecycle(this.location, {AppDatabase? database})
    : database = database ?? AppDatabase.local(location: location);

  final DatabaseLocationService location;
  final AppDatabase database;
  bool _closed = false;

  bool get isClosed => _closed;

  Future<File> getDatabaseFile() => location.getDatabaseFile();

  Future<void> closeForRestore() async {
    if (_closed) return;
    await database.close();
    _closed = true;
  }

  Future<void> dispose() => closeForRestore();
}
