import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DatabaseLocationService {
  const DatabaseLocationService({
    this.supportDirectory,
    this.legacySupportDirectory,
  });

  final Future<Directory> Function()? supportDirectory;
  final Future<Directory?> Function()? legacySupportDirectory;

  static const databaseFileName = 'dreamt_billing.sqlite';

  Future<File> getDatabaseFile() async {
    if (supportDirectory != null) {
      final directory = await supportDirectory!();
      await directory.create(recursive: true);
      return File(p.join(directory.path, databaseFileName));
    }

    final legacyDirectory = legacySupportDirectory == null
        ? _legacySupportDirectory()
        : await legacySupportDirectory!();
    if (legacyDirectory != null) {
      final legacyDatabase = File(
        p.join(legacyDirectory.path, databaseFileName),
      );
      if (await legacyDatabase.exists()) {
        return legacyDatabase;
      }
    }

    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    return File(p.join(directory.path, databaseFileName));
  }

  Directory? _legacySupportDirectory() {
    final appData = Platform.environment['APPDATA']?.trim();
    if (appData == null || appData.isEmpty) return null;
    return Directory(p.join(appData, 'com.jaytex', 'Dreamt Billing'));
  }
}
