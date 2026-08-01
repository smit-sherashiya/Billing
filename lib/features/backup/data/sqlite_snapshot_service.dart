import 'dart:io';

import '../../../core/database/app_database.dart';

class SqliteSnapshotService {
  const SqliteSnapshotService(this.database);

  final AppDatabase database;

  Future<File> createSnapshot(File destination) async {
    if (await destination.exists()) {
      throw FileSystemException(
        'The temporary SQLite snapshot already exists.',
        destination.path,
      );
    }
    await destination.parent.create(recursive: true);
    await database.customStatement('VACUUM INTO ?', [destination.path]);
    if (!await destination.exists() || await destination.length() == 0) {
      throw FileSystemException(
        'SQLite did not create a valid snapshot file.',
        destination.path,
      );
    }
    return destination;
  }
}
