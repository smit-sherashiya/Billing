import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DatabaseLocationService {
  const DatabaseLocationService({this.supportDirectory});

  final Future<Directory> Function()? supportDirectory;

  Future<File> getDatabaseFile() async {
    final directory = supportDirectory == null
        ? await getApplicationSupportDirectory()
        : await supportDirectory!();
    await directory.create(recursive: true);
    return File(p.join(directory.path, 'dreamt_billing.sqlite'));
  }
}
