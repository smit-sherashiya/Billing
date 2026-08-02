import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/database/app_database.dart';
import '../domain/pdf_folder_repository.dart';

class DriftPdfFolderRepository implements PdfFolderRepository {
  DriftPdfFolderRepository(
    this._database, {
    Future<Directory> Function()? documentsDirectory,
  }) : _documentsDirectory =
           documentsDirectory ??
           (() async =>
               Directory((await getApplicationDocumentsDirectory()).path));

  static const settingKey = 'pdf_root_folder';

  final AppDatabase _database;
  final Future<Directory> Function() _documentsDirectory;

  @override
  Future<String> getDefaultRootFolder() async {
    final documents = await _documentsDirectory();
    final legacy = Directory(p.join(documents.path, 'Dreamt Billing'));
    final branded = Directory(p.join(documents.path, 'SpeedyBill'));
    if (await legacy.exists() && !await branded.exists()) {
      return p.normalize(legacy.path);
    }
    return p.normalize(branded.path);
  }

  @override
  Future<String> getRootFolder() async {
    final setting = await (_database.select(
      _database.appSettings,
    )..where((row) => row.settingKey.equals(settingKey))).getSingleOrNull();
    final configured = setting?.settingValue.trim();
    return configured == null || configured.isEmpty
        ? getDefaultRootFolder()
        : p.normalize(configured);
  }

  @override
  Future<void> setRootFolder(String path) async {
    final value = path.trim();
    if (value.isEmpty) {
      throw const FormatException('Select a valid local PDF folder.');
    }
    final normalized = p.normalize(p.absolute(value));
    await Directory(normalized).create(recursive: true);
    await _database
        .into(_database.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            settingKey: settingKey,
            settingValue: normalized,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }
}
