import 'dart:io';
import 'dart:typed_data';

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

  test(
    'correct paths are sanitized and latest files update atomically',
    () async {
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
        first.latestFilePath,
        '$root${Platform.pathSeparator}2026_27'
        '${Platform.pathSeparator}Challans'
        '${Platform.pathSeparator}Challan_42.pdf',
      );
      expect(await File(first.latestFilePath).readAsBytes(), [1, 2, 3]);
      expect(await File(first.revisionFilePath).readAsBytes(), [1, 2, 3]);

      final second = await service.save(
        kind: PdfDocumentKind.challan,
        financialYear: '2026/27',
        documentNumber: 42,
        revisionNumber: 2,
        bytes: Uint8List.fromList([4, 5, 6]),
      );
      expect(second.latestFilePath, first.latestFilePath);
      expect(await File(second.latestFilePath).readAsBytes(), [4, 5, 6]);
      expect(await File(first.revisionFilePath).readAsBytes(), [1, 2, 3]);
      expect(await File(second.revisionFilePath).readAsBytes(), [4, 5, 6]);

      final temporaryFiles = await Directory(
        File(second.latestFilePath).parent.path,
      ).list().where((entry) => entry.path.endsWith('.tmp')).toList();
      expect(temporaryFiles, isEmpty);
    },
  );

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
}
