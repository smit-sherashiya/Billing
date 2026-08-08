import 'package:flutter/foundation.dart';

import '../domain/sales_register_repository.dart';
import '../domain/sales_register_validator.dart';
import 'sales_register_export_service.dart';

enum SalesRegisterExportState {
  idle,
  generating,
  success,
  validationBlocked,
  failed,
}

class SalesRegisterExportController extends ChangeNotifier {
  SalesRegisterExportController({
    required SalesRegisterRepository repository,
    required SalesRegisterExportService exportService,
  }) : _repository = repository,
       _exportService = exportService;

  final SalesRegisterRepository _repository;
  final SalesRegisterExportService _exportService;

  List<String> _financialYears = const [];
  String? _selectedFinancialYear;
  int _eligibleCount = 0;
  bool _loading = false;
  bool _exporting = false;
  SalesRegisterExportState _state = SalesRegisterExportState.idle;
  String? _savedPath;
  SalesRegisterValidationResult? _validation;
  Object? _error;

  List<String> get financialYears => _financialYears;
  String? get selectedFinancialYear => _selectedFinancialYear;
  int get eligibleCount => _eligibleCount;
  bool get loading => _loading;
  bool get exporting => _exporting;
  SalesRegisterExportState get state => _state;
  String? get savedPath => _savedPath;
  SalesRegisterValidationResult? get validation => _validation;
  Object? get error => _error;

  Future<void> initialize(String currentFinancialYear) async {
    _loading = true;
    _selectedFinancialYear = currentFinancialYear;
    _state = SalesRegisterExportState.idle;
    _savedPath = null;
    _validation = null;
    _error = null;
    notifyListeners();
    try {
      final available = await _repository.listAvailableFinancialYears();
      _financialYears = {
        if (currentFinancialYear.trim().isNotEmpty) currentFinancialYear,
        ...available,
      }.toList()..sort((a, b) => b.compareTo(a));
      _eligibleCount = currentFinancialYear.trim().isEmpty
          ? 0
          : await _repository.countEligibleBills(currentFinancialYear);
    } catch (error) {
      _error = error;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> selectFinancialYear(String financialYear) async {
    _selectedFinancialYear = financialYear;
    _loading = true;
    _state = SalesRegisterExportState.idle;
    _savedPath = null;
    _validation = null;
    _error = null;
    notifyListeners();
    try {
      _eligibleCount = await _repository.countEligibleBills(financialYear);
    } catch (error) {
      _error = error;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<SalesRegisterExportResult> export({
    required ConfirmSalesRegisterOverwrite confirmOverwrite,
  }) async {
    final financialYear = _selectedFinancialYear;
    if (financialYear == null || financialYear.isEmpty) {
      _state = SalesRegisterExportState.validationBlocked;
      notifyListeners();
      return const SalesRegisterExportResult.empty();
    }
    _exporting = true;
    _state = SalesRegisterExportState.generating;
    _savedPath = null;
    _validation = null;
    _error = null;
    notifyListeners();
    try {
      final result = await _exportService.export(
        financialYear,
        confirmOverwrite: confirmOverwrite,
      );
      _savedPath = result.savedPath;
      _validation = result.validation;
      _state = switch (result.outcome) {
        SalesRegisterExportOutcome.saved => SalesRegisterExportState.success,
        SalesRegisterExportOutcome.empty ||
        SalesRegisterExportOutcome.incompatibleTax =>
          SalesRegisterExportState.validationBlocked,
        SalesRegisterExportOutcome.cancelled => SalesRegisterExportState.idle,
      };
      return result;
    } catch (error) {
      _error = error;
      _state = SalesRegisterExportState.failed;
      rethrow;
    } finally {
      _exporting = false;
      notifyListeners();
    }
  }

  Future<void> openFile() async {
    final path = _savedPath;
    if (path != null) {
      await _exportService.openFile(path);
    }
  }

  Future<void> openFolder() async {
    final path = _savedPath;
    if (path != null) {
      await _exportService.openFolder(path);
    }
  }
}
