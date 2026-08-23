import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dreamt_billing/core/database/app_database.dart';
import 'package:dreamt_billing/core/services/document_pdf_storage_service.dart';
import 'package:dreamt_billing/features/settings/data/drift_pdf_folder_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late Directory temporary;
  late Directory documents;
  late DriftPdfFolderRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    temporary = await Directory.systemTemp.createTemp(
      'dreamt_billing_pdf_storage_',
    );
    documents = Directory(
      '${temporary.path}${Platform.pathSeparator}Documents',
    );
    repository = DriftPdfFolderRepository(
      database,
      documentsDirectory: () async => documents,
    );
  });

  tearDown(() async {
    await database.close();
    if (await temporary.exists()) {
      await temporary.delete(recursive: true);
    }
  });

  test('default and configured PDF roots use existing app settings', () async {
    expect(
      await repository.getRootFolder(),
      '${documents.path}${Platform.pathSeparator}SpeedyBill',
    );
    final selected =
        '${temporary.path}${Platform.pathSeparator}Client PDF Folder';
    await repository.setRootFolder(selected);

    expect(await repository.getRootFolder(), selected);
    final settings = await database.select(database.appSettings).get();
    expect(settings, hasLength(1));
    expect(settings.single.settingKey, DriftPdfFolderRepository.settingKey);
    expect(settings.single.settingValue, selected);
    expect(database.schemaVersion, AppDatabase.currentSchemaVersion);
  });

  test('legacy PDF root remains the default for an existing install', () async {
    final legacy = Directory(
      '${documents.path}${Platform.pathSeparator}Dreamt Billing',
    );
    await legacy.create(recursive: true);

    expect(await repository.getDefaultRootFolder(), legacy.path);
  });

  test('current saves replace only the canonical file atomically', () async {
    final root = '${temporary.path}${Platform.pathSeparator}PDF Root';
    await repository.setRootFolder(root);
    final service = DocumentPdfStorageService(repository);

    final first = await service.save(
      kind: PdfDocumentKind.challan,
      financialYear: '2026/27',
      documentNumber: 42,
      revisionNumber: 1,
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    expect(
      first.currentFilePath,
      '$root${Platform.pathSeparator}2026_27'
      '${Platform.pathSeparator}Challans'
      '${Platform.pathSeparator}Challan_42.pdf',
    );
    expect(await File(first.currentFilePath).readAsBytes(), [1, 2, 3]);

    final second = await service.save(
      kind: PdfDocumentKind.challan,
      financialYear: '2026/27',
      documentNumber: 42,
      revisionNumber: 2,
      bytes: Uint8List.fromList([4, 5, 6]),
    );
    expect(second.currentFilePath, first.currentFilePath);
    expect(await File(second.currentFilePath).readAsBytes(), [4, 5, 6]);

    final visibleFiles = await Directory(
      File(second.currentFilePath).parent.path,
    ).list().where((entry) => entry is File).cast<File>().toList();
    expect(visibleFiles.map((file) => file.path), [second.currentFilePath]);
    expect(
      visibleFiles.where(
        (file) =>
            file.path.contains(RegExp(r'_r\d{3}|\.tmp|speedybill-backup')),
      ),
      isEmpty,
    );
  });

  test('failed replacement leaves the previous canonical PDF intact', () async {
    final root = '${temporary.path}${Platform.pathSeparator}PDF Root';
    await repository.setRootFolder(root);
    final service = DocumentPdfStorageService(repository);
    final saved = await service.save(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 1,
      revisionNumber: 1,
      bytes: Uint8List.fromList([1, 2, 3]),
    );

    await expectLater(
      service.save(
        kind: PdfDocumentKind.bill,
        financialYear: '2026-27',
        documentNumber: 1,
        revisionNumber: 2,
        bytes: Uint8List(0),
      ),
      throwsA(isA<FileSystemException>()),
    );

    expect(await File(saved.currentFilePath).readAsBytes(), [1, 2, 3]);
    final files = await File(saved.currentFilePath).parent.list().toList();
    expect(files.where((file) => file.path.endsWith('.tmp')), isEmpty);
    expect(files.where((file) => file.path.contains('_r002')), isEmpty);
  });

  test('Open PDF launches only an existing canonical file', () async {
    final root = '${temporary.path}${Platform.pathSeparator}PDF Root';
    await repository.setRootFolder(root);
    final launches = <(String, List<String>)>[];
    final service = DocumentPdfStorageService(
      repository,
      processLauncher: (executable, arguments) async {
        launches.add((executable, arguments));
      },
    );
    final canonical = await service.latestFilePath(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 1,
    );
    await File(canonical).parent.create(recursive: true);
    await File(canonical).writeAsBytes([1]);

    await service.openPdf(canonical);

    expect(launches, hasLength(1));
    expect(launches.single.$2.last, canonical);
    await File(canonical).delete();
    await expectLater(
      service.openPdf(canonical),
      throwsA(isA<FileSystemException>()),
    );
    expect(launches, hasLength(1));
  });

  test('Open Folder recreates a deleted FY/type directory', () async {
    final root = '${temporary.path}${Platform.pathSeparator}PDF Root';
    await repository.setRootFolder(root);
    final launches = <(String, List<String>)>[];
    final service = DocumentPdfStorageService(
      repository,
      processLauncher: (executable, arguments) async {
        launches.add((executable, arguments));
      },
    );
    final canonical = await service.latestFilePath(
      kind: PdfDocumentKind.challan,
      financialYear: '2026-27',
      documentNumber: 1,
    );
    final folder = File(canonical).parent;
    expect(await folder.exists(), isFalse);

    await service.openDocumentFolder(
      kind: PdfDocumentKind.challan,
      financialYear: '2026-27',
      documentNumber: 1,
    );

    expect(await folder.exists(), isTrue);
    expect(launches, hasLength(1));
    expect(launches.single.$2.last, folder.path);
  });

  test('Bill latest path follows the approved folder structure', () async {
    final root = '${temporary.path}${Platform.pathSeparator}PDF Root';
    await repository.setRootFolder(root);
    final service = DocumentPdfStorageService(repository);

    expect(
      await service.latestFilePath(
        kind: PdfDocumentKind.bill,
        financialYear: '2026-27',
        documentNumber: 7,
      ),
      '$root${Platform.pathSeparator}2026-27'
      '${Platform.pathSeparator}Bills'
      '${Platform.pathSeparator}Bill_7.pdf',
    );
  });

  test('valid current PDF passes integrity verification', () async {
    final service = DocumentPdfStorageService(repository);
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    final stored = await service.save(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 11,
      revisionNumber: 2,
      bytes: bytes,
    );

    final result = await service.verifyCurrentPdf(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 11,
      currentRevision: 2,
      storedRevision: 2,
      storedFilePath: stored.currentFilePath,
      storedContentSha256: sha256.convert(bytes).toString(),
    );

    expect(result.isUsable, isTrue);
    expect(result.filePath, stored.currentFilePath);
  });

  test('missing current PDF fails integrity verification', () async {
    final service = DocumentPdfStorageService(repository);
    final canonical = await service.latestFilePath(
      kind: PdfDocumentKind.challan,
      financialYear: '2026-27',
      documentNumber: 12,
    );

    final result = await service.verifyCurrentPdf(
      kind: PdfDocumentKind.challan,
      financialYear: '2026-27',
      documentNumber: 12,
      currentRevision: 1,
      storedRevision: 1,
      storedFilePath: canonical,
      storedContentSha256: sha256.convert([1]).toString(),
    );

    expect(result.failure, PdfIntegrityFailure.missingFile);
  });

  test('modified PDF fails integrity verification', () async {
    final service = DocumentPdfStorageService(repository);
    final original = Uint8List.fromList([5, 6, 7]);
    final stored = await service.save(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 13,
      revisionNumber: 1,
      bytes: original,
    );
    await File(stored.currentFilePath).writeAsBytes([9, 9, 9], flush: true);

    final result = await service.verifyCurrentPdf(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 13,
      currentRevision: 1,
      storedRevision: 1,
      storedFilePath: stored.currentFilePath,
      storedContentSha256: sha256.convert(original).toString(),
    );

    expect(result.failure, PdfIntegrityFailure.hashMismatch);
  });

  test('PDF outside the canonical path or root fails verification', () async {
    final service = DocumentPdfStorageService(repository);
    final outside = File(
      '${temporary.path}${Platform.pathSeparator}outside.pdf',
    );
    final bytes = Uint8List.fromList([7, 8, 9]);
    await outside.writeAsBytes(bytes, flush: true);

    final result = await service.verifyCurrentPdf(
      kind: PdfDocumentKind.challan,
      financialYear: '2026-27',
      documentNumber: 14,
      currentRevision: 1,
      storedRevision: 1,
      storedFilePath: outside.path,
      storedContentSha256: sha256.convert(bytes).toString(),
    );

    expect(result.failure, PdfIntegrityFailure.wrongPath);
  });

  test('old-revision PDF cannot masquerade as current', () async {
    final service = DocumentPdfStorageService(repository);
    final bytes = Uint8List.fromList([10, 11]);
    final stored = await service.save(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 15,
      revisionNumber: 1,
      bytes: bytes,
    );

    final result = await service.verifyCurrentPdf(
      kind: PdfDocumentKind.bill,
      financialYear: '2026-27',
      documentNumber: 15,
      currentRevision: 2,
      storedRevision: 1,
      storedFilePath: stored.currentFilePath,
      storedContentSha256: sha256.convert(bytes).toString(),
    );

    expect(result.failure, PdfIntegrityFailure.wrongRevision);
  });

  test(
    'regenerated valid PDF becomes usable after integrity failure',
    () async {
      final service = DocumentPdfStorageService(repository);
      final firstBytes = Uint8List.fromList([1, 1]);
      final first = await service.save(
        kind: PdfDocumentKind.challan,
        financialYear: '2026-27',
        documentNumber: 16,
        revisionNumber: 1,
        bytes: firstBytes,
      );
      await File(first.currentFilePath).writeAsBytes([2, 2], flush: true);
      final failed = await service.verifyCurrentPdf(
        kind: PdfDocumentKind.challan,
        financialYear: '2026-27',
        documentNumber: 16,
        currentRevision: 1,
        storedRevision: 1,
        storedFilePath: first.currentFilePath,
        storedContentSha256: sha256.convert(firstBytes).toString(),
      );
      expect(failed.isUsable, isFalse);

      final regeneratedBytes = Uint8List.fromList([3, 3, 3]);
      final regenerated = await service.save(
        kind: PdfDocumentKind.challan,
        financialYear: '2026-27',
        documentNumber: 16,
        revisionNumber: 1,
        bytes: regeneratedBytes,
      );
      final usable = await service.verifyCurrentPdf(
        kind: PdfDocumentKind.challan,
        financialYear: '2026-27',
        documentNumber: 16,
        currentRevision: 1,
        storedRevision: 1,
        storedFilePath: regenerated.currentFilePath,
        storedContentSha256: sha256.convert(regeneratedBytes).toString(),
      );

      expect(usable.isUsable, isTrue);
    },
  );
}
