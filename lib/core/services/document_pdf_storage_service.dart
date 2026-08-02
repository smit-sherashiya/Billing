import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../features/settings/domain/pdf_folder_repository.dart';

enum PdfDocumentKind {
  challan(folderName: 'Challans', filePrefix: 'Challan'),
  bill(folderName: 'Bills', filePrefix: 'Bill');

  const PdfDocumentKind({required this.folderName, required this.filePrefix});

  final String folderName;
  final String filePrefix;
}

class StoredPdfFiles {
  const StoredPdfFiles({
    required this.revisionFilePath,
    required this.latestFilePath,
  });

  final String revisionFilePath;
  final String latestFilePath;
}

class DocumentPdfStorageService {
  DocumentPdfStorageService(this._folderRepository);

  final PdfFolderRepository _folderRepository;

  Future<String> latestFilePath({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
  }) async {
    final directory = await _documentDirectory(kind, financialYear);
    return p.join(
      directory.path,
      '${kind.filePrefix}_${_safeNumber(documentNumber)}.pdf',
    );
  }

  Future<StoredPdfFiles> save({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
    required int revisionNumber,
    required Uint8List bytes,
  }) async {
    if (bytes.isEmpty) {
      throw const FileSystemException('The generated PDF is empty.');
    }
    final directory = await _documentDirectory(kind, financialYear);
    await directory.create(recursive: true);
    final prefix = '${kind.filePrefix}_${_safeNumber(documentNumber)}';
    final revisionPrefix =
        '${prefix}_r${revisionNumber.toString().padLeft(3, '0')}';
    var revision = File(p.join(directory.path, '$revisionPrefix.pdf'));
    if (await revision.exists()) {
      revision = File(
        p.join(
          directory.path,
          '${revisionPrefix}_g'
          '${DateTime.now().toUtc().microsecondsSinceEpoch}.pdf',
        ),
      );
    }
    final latest = File(p.join(directory.path, '$prefix.pdf'));

    await _writeAtomically(revision, bytes, overwrite: false);
    await _writeAtomically(latest, bytes, overwrite: true);
    return StoredPdfFiles(
      revisionFilePath: revision.path,
      latestFilePath: latest.path,
    );
  }

  Future<void> openFolder(String filePath) async {
    final file = File(filePath);
    final directory = file.parent;
    if (!await directory.exists()) {
      throw FileSystemException(
        'The PDF folder is no longer available.',
        directory.path,
      );
    }
    if (Platform.isWindows) {
      final result = await Process.run(
        'explorer.exe',
        await file.exists() ? ['/select,', file.path] : [directory.path],
      );
      if (result.exitCode != 0) {
        throw ProcessException(
          'explorer.exe',
          [directory.path],
          '${result.stderr}',
          result.exitCode,
        );
      }
      return;
    }
    final executable = Platform.isMacOS ? 'open' : 'xdg-open';
    final result = await Process.run(executable, [directory.path]);
    if (result.exitCode != 0) {
      throw ProcessException(
        executable,
        [directory.path],
        '${result.stderr}',
        result.exitCode,
      );
    }
  }

  Future<Directory> _documentDirectory(
    PdfDocumentKind kind,
    String financialYear,
  ) async {
    final root = await _folderRepository.getRootFolder();
    return Directory(
      p.join(root, _sanitizeComponent(financialYear), kind.folderName),
    );
  }

  String _safeNumber(int value) {
    if (value <= 0) {
      throw ArgumentError.value(value, 'documentNumber');
    }
    return value.toString();
  }

  String _sanitizeComponent(String value) {
    final sanitized = value
        .trim()
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'[. ]+$'), '')
        .replaceAll(RegExp(r'_+'), '_');
    if (sanitized.isEmpty ||
        _reservedWindowsNames.contains(sanitized.toUpperCase())) {
      throw FormatException('Invalid financial year folder name: $value');
    }
    return sanitized;
  }

  Future<void> _writeAtomically(
    File target,
    Uint8List bytes, {
    required bool overwrite,
  }) async {
    final directory = target.parent;
    await directory.create(recursive: true);
    final stamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    final temporary = File(
      p.join(directory.path, '.${p.basename(target.path)}.$stamp.tmp'),
    );
    File? backup;
    try {
      await temporary.writeAsBytes(bytes, flush: true);
      final exists = await target.exists();
      if (exists && !overwrite) {
        throw FileSystemException(
          'The revision PDF already exists.',
          target.path,
        );
      }
      if (!exists) {
        await temporary.rename(target.path);
        return;
      }
      backup = File('${target.path}.speedybill-backup-$stamp');
      await target.rename(backup.path);
      try {
        await temporary.rename(target.path);
      } on Object {
        if (await backup.exists() && !await target.exists()) {
          await backup.rename(target.path);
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

  static const _reservedWindowsNames = {
    'CON',
    'PRN',
    'AUX',
    'NUL',
    'COM1',
    'COM2',
    'COM3',
    'COM4',
    'COM5',
    'COM6',
    'COM7',
    'COM8',
    'COM9',
    'LPT1',
    'LPT2',
    'LPT3',
    'LPT4',
    'LPT5',
    'LPT6',
    'LPT7',
    'LPT8',
    'LPT9',
  };
}

class FixedPdfFolderRepository implements PdfFolderRepository {
  FixedPdfFolderRepository(this._path);

  String _path;

  @override
  Future<String> getDefaultRootFolder() async => _path;

  @override
  Future<String> getRootFolder() async => _path;

  @override
  Future<void> setRootFolder(String path) async {
    _path = path;
  }
}

class CallbackPdfFolderRepository implements PdfFolderRepository {
  CallbackPdfFolderRepository(this._getPath);

  final Future<String> Function() _getPath;

  @override
  Future<String> getDefaultRootFolder() => _getPath();

  @override
  Future<String> getRootFolder() => _getPath();

  @override
  Future<void> setRootFolder(String path) {
    throw UnsupportedError('This PDF folder provider is read-only.');
  }
}
