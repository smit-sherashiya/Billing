import 'dart:io';
import 'dart:typed_data';

import 'package:dreamt_billing/features/sales_register/application/sales_register_export_controller.dart';
import 'package:dreamt_billing/features/sales_register/application/sales_register_export_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_file_service.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_repository.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_row.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_validator.dart';
import 'package:dreamt_billing/features/sales_register/domain/sales_register_workbook_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/sales_register_test_data.dart';

void main() {
  late _FakeRepository repository;
  late _FakeWorkbook workbook;
  late _FakeFileService files;
  late SalesRegisterExportService service;

  setUp(() {
    repository = _FakeRepository();
    workbook = _FakeWorkbook();
    files = _FakeFileService();
    service = SalesRegisterExportService(
      repository: repository,
      validator: const SalesRegisterValidator(),
      workbookService: workbook,
      fileService: files,
      now: () => DateTime(2026, 8, 8),
    );
  });

  test('empty year does not ask for a path or create a workbook', () async {
    final result = await service.export(
      '2026-27',
      confirmOverwrite: (_) async => true,
    );

    expect(result.outcome, SalesRegisterExportOutcome.empty);
    expect(files.chooseCalls, 0);
    expect(workbook.generateCalls, 0);
    expect(files.saveCalls, 0);
  });

  test('GST validation runs before the save-location dialog', () async {
    repository.rows = [
      salesRegisterRow(
        billNumber: 42,
        sellerStateCode: '24',
        placeOfSupplyStateCode: '27',
      ),
    ];

    final result = await service.export(
      '2026-27',
      confirmOverwrite: (_) async => true,
    );

    expect(result.outcome, SalesRegisterExportOutcome.incompatibleTax);
    expect(result.validation!.affectedBillNumbers, [42]);
    expect(files.chooseCalls, 0);
    expect(workbook.generateCalls, 0);
  });

  test('save-dialog cancellation is harmless', () async {
    repository.rows = [salesRegisterRow()];
    files.path = null;

    final result = await service.export(
      '2026-27',
      confirmOverwrite: (_) async => true,
    );

    expect(result.outcome, SalesRegisterExportOutcome.cancelled);
    expect(workbook.generateCalls, 0);
    expect(files.saveCalls, 0);
  });

  test('existing workbook is never overwritten without confirmation', () async {
    repository.rows = [salesRegisterRow()];
    files.path = r'C:\Exports\register.xlsx';
    files.pathExists = true;

    final declined = await service.export(
      '2026-27',
      confirmOverwrite: (_) async => false,
    );

    expect(declined.outcome, SalesRegisterExportOutcome.cancelled);
    expect(files.saveCalls, 0);

    final accepted = await service.export(
      '2026-27',
      confirmOverwrite: (_) async => true,
    );
    expect(accepted.outcome, SalesRegisterExportOutcome.saved);
    expect(files.lastOverwrite, isTrue);
    expect(files.saveCalls, 1);
  });

  test('filename sanitizes financial year for Windows', () {
    expect(
      service.suggestedFileName('2026/27:*'),
      'SpeedyBill_Sales_Register_2026-27_2026-08-08.xlsx',
    );
  });

  test('every export rebuilds the complete selected FY register', () async {
    repository.rows = [salesRegisterRow()];

    await service.export('2026-27', confirmOverwrite: (_) async => true);
    await service.export('2026-27', confirmOverwrite: (_) async => true);

    expect(repository.listCalls, 2);
    expect(repository.lastListedFinancialYear, '2026-27');
    expect(workbook.generateCalls, 2);
    expect(files.saveCalls, 2);
    expect(
      files.suggestedFileName,
      'SpeedyBill_Sales_Register_2026-27_2026-08-08.xlsx',
    );
  });

  test(
    'controller defaults to current year and supports alternatives',
    () async {
      repository
        ..years = ['2025-26']
        ..counts = {'2026-27': 2, '2025-26': 1};
      final controller = SalesRegisterExportController(
        repository: repository,
        exportService: service,
      );
      addTearDown(controller.dispose);

      await controller.initialize('2026-27');
      expect(controller.state, SalesRegisterExportState.idle);
      expect(controller.selectedFinancialYear, '2026-27');
      expect(controller.financialYears, ['2026-27', '2025-26']);
      expect(controller.eligibleCount, 2);

      await controller.selectFinancialYear('2025-26');
      expect(controller.selectedFinancialYear, '2025-26');
      expect(controller.eligibleCount, 1);
    },
  );

  test('successful export exposes Open File and Open Folder actions', () async {
    repository
      ..rows = [salesRegisterRow()]
      ..counts = {'2026-27': 1};
    files.path = r'C:\Exports\register.xlsx';
    final controller = SalesRegisterExportController(
      repository: repository,
      exportService: service,
    );
    addTearDown(controller.dispose);
    await controller.initialize('2026-27');

    final result = await controller.export(confirmOverwrite: (_) async => true);
    await controller.openFile();
    await controller.openFolder();

    expect(result.outcome, SalesRegisterExportOutcome.saved);
    expect(controller.state, SalesRegisterExportState.success);
    expect(controller.savedPath, files.path);
    expect(files.openedFilePath, files.path);
    expect(files.openedPath, files.path);
  });

  test(
    'file permission or lock failures are surfaced without a saved path',
    () async {
      repository
        ..rows = [salesRegisterRow()]
        ..counts = {'2026-27': 1};
      files.saveError = FileSystemException('Workbook is locked');
      final controller = SalesRegisterExportController(
        repository: repository,
        exportService: service,
      );
      addTearDown(controller.dispose);
      await controller.initialize('2026-27');

      await expectLater(
        controller.export(confirmOverwrite: (_) async => true),
        throwsA(isA<FileSystemException>()),
      );

      expect(controller.savedPath, isNull);
      expect(controller.error, isA<FileSystemException>());
      expect(controller.exporting, isFalse);
      expect(controller.state, SalesRegisterExportState.failed);
    },
  );
}

class _FakeRepository implements SalesRegisterRepository {
  List<SalesRegisterRow> rows = [];
  List<String> years = [];
  Map<String, int> counts = {};
  int listCalls = 0;
  String? lastListedFinancialYear;

  @override
  Future<int> countEligibleBills(String financialYear) async =>
      counts[financialYear] ?? rows.length;

  @override
  Future<List<String>> listAvailableFinancialYears() async => years;

  @override
  Future<List<SalesRegisterRow>> listEligibleBills(String financialYear) async {
    listCalls++;
    lastListedFinancialYear = financialYear;
    return rows;
  }
}

class _FakeWorkbook implements SalesRegisterWorkbookService {
  int generateCalls = 0;

  @override
  Uint8List generate(List<SalesRegisterRow> rows) {
    generateCalls++;
    return Uint8List.fromList([1, 2, 3]);
  }
}

class _FakeFileService implements SalesRegisterFileService {
  String? path = r'C:\Exports\register.xlsx';
  bool pathExists = false;
  int chooseCalls = 0;
  int saveCalls = 0;
  bool? lastOverwrite;
  String? suggestedFileName;
  String? openedFilePath;
  String? openedPath;
  Object? saveError;

  @override
  Future<String?> chooseSavePath(String suggestedFileName) async {
    chooseCalls++;
    this.suggestedFileName = suggestedFileName;
    return path;
  }

  @override
  Future<bool> exists(String path) async => pathExists;

  @override
  Future<void> openFile(String savedFilePath) async {
    openedFilePath = savedFilePath;
  }

  @override
  Future<void> openFolder(String savedFilePath) async {
    openedPath = savedFilePath;
  }

  @override
  Future<void> save(
    String path,
    Uint8List bytes, {
    required bool overwrite,
  }) async {
    if (saveError case final error?) {
      throw error;
    }
    saveCalls++;
    lastOverwrite = overwrite;
  }
}
