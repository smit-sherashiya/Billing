import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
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
  const StoredPdfFiles({required this.currentFilePath});

  final String currentFilePath;
}

enum PdfIntegrityFailure {
  missingMetadata,
  wrongRevision,
  wrongPath,
  missingFile,
  hashMismatch,
  unreadableFile,
}

class PdfIntegrityResult {
  const PdfIntegrityResult.usable(this.filePath) : failure = null;

  const PdfIntegrityResult.unavailable(this.failure) : filePath = null;

  final String? filePath;
  final PdfIntegrityFailure? failure;

  bool get isUsable => failure == null && filePath != null;
}

typedef PdfProcessLauncher =
    Future<void> Function(String executable, List<String> arguments);

class DocumentPdfStorageService {
  DocumentPdfStorageService(
    this._folderRepository, {
    PdfProcessLauncher? processLauncher,
  }) : _processLauncher = processLauncher ?? _launchProcess;

  final PdfFolderRepository _folderRepository;
  final PdfProcessLauncher _processLauncher;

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
    if (revisionNumber <= 0) {
      throw ArgumentError.value(revisionNumber, 'revisionNumber');
    }
    final directory = await _documentDirectory(kind, financialYear);
    await directory.create(recursive: true);
    final prefix = '${kind.filePrefix}_${_safeNumber(documentNumber)}';
    final current = File(p.join(directory.path, '$prefix.pdf'));

    await _writeAtomically(current, bytes);
    // Generated-document metadata records the canonical current file.
    // Historical document data remains in database revisions and can be
    // rendered explicitly without accumulating user-visible _rXXX files.
    return StoredPdfFiles(currentFilePath: current.path);
  }

  Future<bool> currentFileExists({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
  }) async {
    final path = await latestFilePath(
      kind: kind,
      financialYear: financialYear,
      documentNumber: documentNumber,
    );
    return File(path).exists();
  }

  Future<PdfIntegrityResult> verifyCurrentPdf({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
    required int currentRevision,
    required int? storedRevision,
    required String? storedFilePath,
    required String? storedContentSha256,
  }) async {
    if (storedRevision == null ||
        storedFilePath == null ||
        storedContentSha256 == null ||
        storedContentSha256.trim().isEmpty) {
      return const PdfIntegrityResult.unavailable(
        PdfIntegrityFailure.missingMetadata,
      );
    }
    if (storedRevision != currentRevision) {
      return const PdfIntegrityResult.unavailable(
        PdfIntegrityFailure.wrongRevision,
      );
    }
    final canonical = _normalizedAbsolute(
      await latestFilePath(
        kind: kind,
        financialYear: financialYear,
        documentNumber: documentNumber,
      ),
    );
    if (!p.isAbsolute(storedFilePath) ||
        !_samePath(_normalizedAbsolute(storedFilePath), canonical)) {
      return const PdfIntegrityResult.unavailable(
        PdfIntegrityFailure.wrongPath,
      );
    }
    final file = File(canonical);
    if (!file.existsSync()) {
      return const PdfIntegrityResult.unavailable(
        PdfIntegrityFailure.missingFile,
      );
    }
    try {
      final actual = sha256.convert(file.readAsBytesSync()).toString();
      if (actual.toLowerCase() != storedContentSha256.trim().toLowerCase()) {
        return const PdfIntegrityResult.unavailable(
          PdfIntegrityFailure.hashMismatch,
        );
      }
    } on Object {
      return const PdfIntegrityResult.unavailable(
        PdfIntegrityFailure.unreadableFile,
      );
    }
    return PdfIntegrityResult.usable(canonical);
  }

  Future<void> openPdf(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('The current PDF is missing.', file.path);
    }
    if (Platform.isWindows) {
      await _processLauncher('rundll32.exe', [
        'url.dll,FileProtocolHandler',
        file.path,
      ]);
      return;
    }
    await _processLauncher(Platform.isMacOS ? 'open' : 'xdg-open', [file.path]);
  }

  Future<void> openDocumentFolder({
    required PdfDocumentKind kind,
    required String financialYear,
    required int documentNumber,
  }) async {
    await openFolder(
      await latestFilePath(
        kind: kind,
        financialYear: financialYear,
        documentNumber: documentNumber,
      ),
    );
  }

  Future<void> openFolder(String filePath) async {
    final file = File(filePath);
    final directory = file.parent;
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    if (Platform.isWindows) {
      await _processLauncher(
        'explorer.exe',
        await file.exists() ? ['/select,', file.path] : [directory.path],
      );
      return;
    }
    await _processLauncher(Platform.isMacOS ? 'open' : 'xdg-open', [
      directory.path,
    ]);
  }

  static Future<void> _launchProcess(
    String executable,
    List<String> arguments,
  ) async {
    final result = await Process.run(executable, arguments);
    if (result.exitCode != 0) {
      throw ProcessException(
        executable,
        arguments,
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

  Future<void> _writeAtomically(File target, Uint8List bytes) async {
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

  String _normalizedAbsolute(String path) => p.normalize(p.absolute(path));

  bool _samePath(String left, String right) => Platform.isWindows
      ? left.toLowerCase() == right.toLowerCase()
      : left == right;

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
