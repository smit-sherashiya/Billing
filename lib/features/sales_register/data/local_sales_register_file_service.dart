import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;

import '../domain/sales_register_file_service.dart';

class LocalSalesRegisterFileService implements SalesRegisterFileService {
  const LocalSalesRegisterFileService();

  static const _xlsxType = XTypeGroup(
    label: 'Excel workbook',
    extensions: ['xlsx'],
    mimeTypes: [
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    ],
  );

  @override
  Future<String?> chooseSavePath(String suggestedFileName) async {
    final location = await getSaveLocation(
      suggestedName: suggestedFileName,
      acceptedTypeGroups: const [_xlsxType],
    );
    return location?.path;
  }

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<void> save(
    String path,
    Uint8List bytes, {
    required bool overwrite,
  }) async {
    final target = File(path);
    final directory = target.parent;
    if (!await directory.exists()) {
      throw FileSystemException(
        'The selected folder is no longer available.',
        directory.path,
      );
    }
    final targetExists = await target.exists();
    if (targetExists && !overwrite) {
      throw SalesRegisterFileAlreadyExistsException(path);
    }

    final stamp = DateTime.now().microsecondsSinceEpoch;
    final temporary = File(
      p.join(directory.path, '.${p.basename(path)}.$stamp.tmp'),
    );
    File? backup;
    try {
      await temporary.writeAsBytes(bytes, flush: true);
      if (!targetExists) {
        await temporary.rename(path);
        return;
      }

      backup = File('$path.speedybill-backup-$stamp');
      await target.rename(backup.path);
      try {
        await temporary.rename(path);
      } catch (_) {
        if (await backup.exists() && !await target.exists()) {
          await backup.rename(path);
        }
        rethrow;
      }
      if (await backup.exists()) {
        await backup.delete();
      }
    } finally {
      if (await temporary.exists()) {
        await temporary.delete();
      }
    }
  }

  @override
  Future<void> openFile(String savedFilePath) async {
    if (!await File(savedFilePath).exists()) {
      throw FileSystemException(
        'The exported workbook is no longer available.',
        savedFilePath,
      );
    }
    if (Platform.isWindows) {
      await Process.start(savedFilePath, const [], runInShell: true);
      return;
    }
    final executable = Platform.isMacOS ? 'open' : 'xdg-open';
    final result = await Process.run(executable, [savedFilePath]);
    if (result.exitCode != 0) {
      throw ProcessException(
        executable,
        [savedFilePath],
        '${result.stderr}',
        result.exitCode,
      );
    }
  }

  @override
  Future<void> openFolder(String savedFilePath) async {
    final file = File(savedFilePath);
    if (Platform.isWindows) {
      final result = await Process.run('explorer.exe', ['/select,', file.path]);
      if (result.exitCode != 0) {
        await Process.run('explorer.exe', [file.parent.path]);
      }
      return;
    }
    final executable = Platform.isMacOS ? 'open' : 'xdg-open';
    final result = await Process.run(executable, [file.parent.path]);
    if (result.exitCode != 0) {
      throw ProcessException(
        executable,
        [file.parent.path],
        '${result.stderr}',
        result.exitCode,
      );
    }
  }
}
