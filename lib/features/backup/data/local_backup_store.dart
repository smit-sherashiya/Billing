import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../../../core/database/app_database.dart';
import '../domain/backup_models.dart';

class BackupStoreLocation {
  const BackupStoreLocation({this.rootDirectory});

  final Future<Directory> Function()? rootDirectory;

  Future<Directory> root() async {
    if (rootDirectory != null) {
      return rootDirectory!();
    }
    final localAppData = Platform.environment['LOCALAPPDATA']?.trim();
    if (localAppData == null || localAppData.isEmpty) {
      throw const FileSystemException(
        'The Windows LocalAppData folder is unavailable.',
      );
    }
    return Directory(
      p.join(localAppData, 'com.jaytex', 'Dreamt Billing Backup Store'),
    );
  }
}

class SqliteValidationResult {
  const SqliteValidationResult({
    required this.schemaVersion,
    required this.integrityOk,
    required this.foreignKeysOk,
  });

  final int schemaVersion;
  final bool integrityOk;
  final bool foreignKeysOk;

  bool get valid => integrityOk && foreignKeysOk;
}

class LocalBackupStore {
  LocalBackupStore({
    BackupStoreLocation location = const BackupStoreLocation(),
    this.maximumDailyBackups = 30,
    this.maximumMonthlyBackups = 12,
    Future<void> Function(File file)? retentionDeleter,
    DateTime Function()? clock,
  }) : _location = location,
       _retentionDeleter = retentionDeleter ?? _deleteFile,
       _clock = clock ?? DateTime.now;

  static const databaseEntryName = 'database.sqlite';
  static const manifestEntryName = 'manifest.json';
  static const managedPrefix = 'SpeedyBill_Data_';
  static const legacyManagedPrefix = 'Dreamt_Billing_Data_';
  static const backupExtension = '.dbbackup';

  final BackupStoreLocation _location;
  final int maximumDailyBackups;
  final int maximumMonthlyBackups;
  final Future<void> Function(File file) _retentionDeleter;
  final DateTime Function() _clock;

  Future<Directory> get rootDirectory => _location.root();

  Future<Directory> get dailyDirectory async =>
      Directory(p.join((await rootDirectory).path, 'Daily'));

  Future<Directory> get beforeRestoreDirectory async =>
      Directory(p.join((await rootDirectory).path, 'Before Restore'));

  Future<Directory> get temporaryDirectory async =>
      Directory(p.join((await rootDirectory).path, 'Temporary'));

  Future<void> initialize() async {
    final root = await rootDirectory;
    final daily = await dailyDirectory;
    final beforeRestore = await beforeRestoreDirectory;
    final temporary = await temporaryDirectory;
    for (final directory in [root, daily, beforeRestore, temporary]) {
      await directory.create(recursive: true);
    }
  }

  Future<void> cleanupTemporaryFiles() async {
    await initialize();
    final temporary = await temporaryDirectory;
    await for (final entity in temporary.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!_hasManagedPrefix(name)) continue;
      if (name.endsWith('.snapshot') ||
          name.endsWith('.partial') ||
          name.endsWith('.restore') ||
          name.endsWith('.validate')) {
        await entity.delete();
      }
    }
  }

  Future<File> temporaryFile(String suffix) async {
    await initialize();
    final directory = await temporaryDirectory;
    final stamp = _clock().toUtc().microsecondsSinceEpoch;
    return File(p.join(directory.path, '$managedPrefix$stamp.$suffix'));
  }

  Future<File> finalPackageFile(BackupType type, DateTime createdAtUtc) async {
    await initialize();
    final targetDirectory = type == BackupType.beforeRestore
        ? await beforeRestoreDirectory
        : await dailyDirectory;
    final local = indiaTime(createdAtUtc);
    final date =
        '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}'
        '${local.minute.toString().padLeft(2, '0')}'
        '${local.second.toString().padLeft(2, '0')}';
    var candidate = File(
      p.join(targetDirectory.path, '$managedPrefix${date}_$time.dbbackup'),
    );
    var suffix = 1;
    while (await candidate.exists()) {
      candidate = File(
        p.join(
          targetDirectory.path,
          '$managedPrefix${date}_${time}_${suffix.toString().padLeft(2, '0')}'
          '.dbbackup',
        ),
      );
      suffix++;
    }
    return candidate;
  }

  Future<void> writePackage({
    required File destination,
    required File snapshot,
    required BackupManifest manifest,
  }) async {
    if (!await _isInsideTemporary(destination)) {
      throw FileSystemException(
        'Backup packages may be assembled only in the managed temporary folder.',
        destination.path,
      );
    }
    final encoder = ZipFileEncoder();
    try {
      encoder.create(destination.path);
      await encoder.addFile(snapshot, databaseEntryName);
      encoder.addArchiveFile(
        ArchiveFile.string(manifestEntryName, manifest.encode()),
      );
      await encoder.close();
    } on Object {
      if (await destination.exists()) {
        await destination.delete();
      }
      rethrow;
    }
  }

  Future<BackupRestorePoint> validatePackage(File package) async {
    BackupManifest? manifest;
    try {
      if (!await package.exists() || await package.length() == 0) {
        throw const BackupValidationException('The backup file is missing.');
      }
      final input = InputFileStream(package.path);
      try {
        final archive = ZipDecoder().decodeStream(input);
        final files = archive.files.where((entry) => entry.isFile).toList();
        if (files.length != 2 ||
            files.map((entry) => entry.name).toSet().difference({
              databaseEntryName,
              manifestEntryName,
            }).isNotEmpty) {
          throw const BackupValidationException(
            'The backup package contains unexpected files.',
          );
        }
        final manifestEntry = archive.findFile(manifestEntryName);
        final databaseEntry = archive.findFile(databaseEntryName);
        if (manifestEntry == null || databaseEntry == null) {
          throw const BackupValidationException(
            'The backup manifest or database is missing.',
          );
        }
        manifest = BackupManifest.decode(
          utf8.decode(manifestEntry.readBytes()!),
        );
        if (manifest.formatVersion != BackupManifest.currentFormatVersion) {
          throw const BackupValidationException(
            'This backup format is not supported.',
          );
        }
        if (manifest.schemaVersion > AppDatabase.currentSchemaVersion) {
          return _point(
            package,
            status: BackupValidationStatus.incompatible,
            manifest: manifest,
            message:
                'This backup was created by a newer database version and '
                'cannot be restored safely.',
          );
        }
        if (manifest.schemaVersion < 1) {
          throw const BackupValidationException(
            'The backup database version is invalid.',
          );
        }
        final extracted = await temporaryFile('validate');
        final output = OutputFileStream(extracted.path);
        try {
          databaseEntry.writeContent(output);
          await output.close();
          final length = await extracted.length();
          if (length != manifest.databaseSizeBytes) {
            throw const BackupValidationException(
              'The backup database size does not match its manifest.',
            );
          }
          final checksum = await sha256.bind(extracted.openRead()).first;
          if (checksum.toString() != manifest.databaseSha256) {
            throw const BackupValidationException(
              'The backup database checksum is invalid.',
            );
          }
          final sqlite = validateSqlite(extracted);
          if (!sqlite.valid || sqlite.schemaVersion != manifest.schemaVersion) {
            throw const BackupValidationException(
              'The backup database failed SQLite validation.',
            );
          }
        } finally {
          if (await extracted.exists()) {
            await extracted.delete();
          }
        }
      } finally {
        await input.close();
      }
      return _point(
        package,
        status: BackupValidationStatus.valid,
        manifest: manifest,
      );
    } on Object catch (error) {
      return _point(
        package,
        status: BackupValidationStatus.invalid,
        manifest: manifest,
        message: error is BackupValidationException
            ? error.message
            : 'The backup could not be validated.',
      );
    }
  }

  Future<File> extractDatabase(BackupRestorePoint point) async {
    if (!point.canRestore || !await isManagedPackage(File(point.packagePath))) {
      throw const BackupValidationException(
        'Select a valid managed restore point.',
      );
    }
    final package = File(point.packagePath);
    final input = InputFileStream(package.path);
    final destination = await temporaryFile('restore');
    try {
      final archive = ZipDecoder().decodeStream(input);
      final entry = archive.findFile(databaseEntryName);
      if (entry == null) {
        throw const BackupValidationException(
          'The backup database is missing.',
        );
      }
      final output = OutputFileStream(destination.path);
      entry.writeContent(output);
      await output.close();
    } finally {
      await input.close();
    }
    final checksum = await sha256.bind(destination.openRead()).first;
    if (checksum.toString() != point.manifest!.databaseSha256) {
      await destination.delete();
      throw const BackupValidationException(
        'The extracted database checksum is invalid.',
      );
    }
    return destination;
  }

  SqliteValidationResult validateSqlite(File file) {
    Database? database;
    try {
      database = sqlite3.open(file.path, mode: OpenMode.readOnly);
      final integrityRows = database.select('PRAGMA integrity_check');
      final integrityOk =
          integrityRows.length == 1 &&
          '${integrityRows.first.values.first}'.toLowerCase() == 'ok';
      final foreignKeysOk = database.select('PRAGMA foreign_key_check').isEmpty;
      return SqliteValidationResult(
        schemaVersion: database.userVersion,
        integrityOk: integrityOk,
        foreignKeysOk: foreignKeysOk,
      );
    } finally {
      database?.close();
    }
  }

  Future<List<BackupRestorePoint>> listRestorePoints() async {
    await initialize();
    final packages = <File>[];
    for (final directory in [
      await dailyDirectory,
      await beforeRestoreDirectory,
    ]) {
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is File && await isManagedPackage(entity)) {
          packages.add(entity);
        }
      }
    }
    final points = <BackupRestorePoint>[];
    for (final package in packages) {
      points.add(await validatePackage(package));
    }
    points.sort((a, b) {
      final aDate = a.manifest?.createdAtUtc;
      final bDate = b.manifest?.createdAtUtc;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return points;
  }

  Future<String?> pruneAfterSuccessfulBackup({
    Set<String> protectedPackagePaths = const {},
  }) async {
    try {
      final valid = (await listRestorePoints())
          .where((point) => point.canRestore)
          .toList();
      final automatic =
          valid
              .where((point) => point.manifest!.type == BackupType.automatic)
              .toList()
            ..sort(
              (a, b) =>
                  b.manifest!.createdAtUtc.compareTo(a.manifest!.createdAtUtc),
            );
      final retained = <String>{
        ...automatic
            .take(maximumDailyBackups)
            .map((point) => _pathKey(point.packagePath)),
      };
      final representedMonths = <String>{};
      for (final point in automatic) {
        final month = _indiaMonthKey(point.manifest!.createdAtUtc);
        if (!representedMonths.add(month)) continue;
        if (representedMonths.length > maximumMonthlyBackups) break;
        retained.add(_pathKey(point.packagePath));
      }
      if (retained.isEmpty && automatic.isNotEmpty) {
        // Retention settings must never remove the only valid recovery point.
        retained.add(_pathKey(automatic.first.packagePath));
      }
      retained.addAll(protectedPackagePaths.map(_pathKey));

      for (final point in automatic) {
        if (retained.contains(_pathKey(point.packagePath))) continue;
        final file = File(point.packagePath);
        if (await isManagedPackage(file) && await file.exists()) {
          await _retentionDeleter(file);
        }
      }
      return null;
    } on Object {
      return 'The new backup is safe, but older backups could not be pruned.';
    }
  }

  Future<bool> isManagedPackage(File file) async {
    final root = p.normalize(p.absolute((await rootDirectory).path));
    final daily = p.normalize(p.absolute((await dailyDirectory).path));
    final before = p.normalize(p.absolute((await beforeRestoreDirectory).path));
    final normalized = p.normalize(p.absolute(file.path));
    final parent = p.dirname(normalized);
    final name = p.basename(normalized);
    return p.isWithin(root, normalized) &&
        (parent == daily || parent == before) &&
        _hasManagedPrefix(name) &&
        name.endsWith(backupExtension);
  }

  bool _hasManagedPrefix(String name) =>
      name.startsWith(managedPrefix) || name.startsWith(legacyManagedPrefix);

  String _indiaMonthKey(DateTime utc) {
    final local = indiaTime(utc);
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}';
  }

  String _pathKey(String path) {
    final normalized = p.normalize(p.absolute(path));
    return Platform.isWindows ? normalized.toLowerCase() : normalized;
  }

  static Future<void> _deleteFile(File file) => file.delete();

  Future<bool> _isInsideTemporary(File file) async {
    final temporary = p.normalize(p.absolute((await temporaryDirectory).path));
    return p.dirname(p.normalize(p.absolute(file.path))) == temporary;
  }

  BackupRestorePoint _point(
    File file, {
    required BackupValidationStatus status,
    BackupManifest? manifest,
    String? message,
  }) {
    final path = p.normalize(p.absolute(file.path));
    return BackupRestorePoint(
      id: sha256.convert(utf8.encode(path)).toString(),
      packagePath: path,
      packageSizeBytes: file.existsSync() ? file.lengthSync() : 0,
      status: status,
      manifest: manifest,
      validationMessage: message,
    );
  }
}
