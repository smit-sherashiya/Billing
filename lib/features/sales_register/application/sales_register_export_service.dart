import '../domain/sales_register_file_service.dart';
import '../domain/sales_register_repository.dart';
import '../domain/sales_register_validator.dart';
import '../domain/sales_register_workbook_service.dart';

enum SalesRegisterExportOutcome { saved, empty, incompatibleTax, cancelled }

class SalesRegisterExportResult {
  const SalesRegisterExportResult._({
    required this.outcome,
    this.savedPath,
    this.validation,
  });

  const SalesRegisterExportResult.saved(String path)
    : this._(outcome: SalesRegisterExportOutcome.saved, savedPath: path);

  const SalesRegisterExportResult.empty()
    : this._(outcome: SalesRegisterExportOutcome.empty);

  const SalesRegisterExportResult.incompatible(
    SalesRegisterValidationResult result,
  ) : this._(
        outcome: SalesRegisterExportOutcome.incompatibleTax,
        validation: result,
      );

  const SalesRegisterExportResult.cancelled()
    : this._(outcome: SalesRegisterExportOutcome.cancelled);

  final SalesRegisterExportOutcome outcome;
  final String? savedPath;
  final SalesRegisterValidationResult? validation;
}

typedef ConfirmSalesRegisterOverwrite = Future<bool> Function(String path);

class SalesRegisterExportService {
  SalesRegisterExportService({
    required SalesRegisterRepository repository,
    required SalesRegisterValidator validator,
    required SalesRegisterWorkbookService workbookService,
    required SalesRegisterFileService fileService,
    DateTime Function()? now,
  }) : _repository = repository,
       _validator = validator,
       _workbookService = workbookService,
       _fileService = fileService,
       _now = now ?? DateTime.now;

  final SalesRegisterRepository _repository;
  final SalesRegisterValidator _validator;
  final SalesRegisterWorkbookService _workbookService;
  final SalesRegisterFileService _fileService;
  final DateTime Function() _now;

  Future<SalesRegisterExportResult> export(
    String financialYear, {
    required ConfirmSalesRegisterOverwrite confirmOverwrite,
  }) async {
    final rows = await _repository.listEligibleBills(financialYear);
    if (rows.isEmpty) {
      return const SalesRegisterExportResult.empty();
    }
    final validation = _validator.validate(rows);
    if (!validation.isValid) {
      return SalesRegisterExportResult.incompatible(validation);
    }

    final suggestedName = suggestedFileName(financialYear, exportDate: _now());
    final path = await _fileService.chooseSavePath(suggestedName);
    if (path == null) {
      return const SalesRegisterExportResult.cancelled();
    }
    var overwrite = false;
    if (await _fileService.exists(path)) {
      overwrite = await confirmOverwrite(path);
      if (!overwrite) {
        return const SalesRegisterExportResult.cancelled();
      }
    }

    final bytes = _workbookService.generate(rows);
    await _fileService.save(path, bytes, overwrite: overwrite);
    return SalesRegisterExportResult.saved(path);
  }

  String suggestedFileName(String financialYear, {DateTime? exportDate}) {
    final sanitized = financialYear
        .trim()
        .replaceAll(RegExp(r'[<>:"/\\|?*]+'), '-')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^[-_.]+|[-_.]+$'), '');
    final safeYear = sanitized.isEmpty ? 'Unknown_FY' : sanitized;
    final date = exportDate ?? _now();
    final dateStamp =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    return 'SpeedyBill_Sales_Register_${safeYear}_$dateStamp.xlsx';
  }

  Future<void> openFile(String savedFilePath) =>
      _fileService.openFile(savedFilePath);

  Future<void> openFolder(String savedFilePath) =>
      _fileService.openFolder(savedFilePath);
}
