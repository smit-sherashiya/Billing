import 'dart:io';

import 'package:dreamt_billing/core/database/database_location.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('existing legacy database is reused after rebranding', () async {
    final root = await Directory.systemTemp.createTemp(
      'speedybill_legacy_database_',
    );
    addTearDown(() async {
      if (await root.exists()) await root.delete(recursive: true);
    });
    final legacyDirectory = Directory(p.join(root.path, 'legacy'));
    await legacyDirectory.create(recursive: true);
    final legacyDatabase = File(
      p.join(legacyDirectory.path, DatabaseLocationService.databaseFileName),
    );
    await legacyDatabase.writeAsBytes([1, 2, 3]);

    final location = DatabaseLocationService(
      legacySupportDirectory: () async => legacyDirectory,
    );

    expect((await location.getDatabaseFile()).path, legacyDatabase.path);
    expect(await legacyDatabase.readAsBytes(), [1, 2, 3]);
  });
}
