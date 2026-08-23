import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/services/document_pdf_storage_service.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/document_action_bar.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../domain/bill.dart';
import '../domain/bill_calculator.dart';
import '../domain/bill_validation_service.dart';

class BillEditorScreen extends ConsumerStatefulWidget {
  const BillEditorScreen({super.key, this.challanId, this.billId});

  final int? challanId;
  final int? billId;

  @override
  ConsumerState<BillEditorScreen> createState() => _BillEditorScreenState();
}

class _BillEditorScreenState extends ConsumerState<BillEditorScreen> {
  final _dueDays = TextEditingController();
  final _rate = TextEditingController();
  final _placeState = TextEditingController();
  final _placeStateCode = TextEditingController();
  final _remark = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _printing = false;
  bool _editing = true;
  bool _dirty = false;
  bool _pdfFailed = false;
  Object? _loadError;
  String? _latestPdfPath;
  Bill? _bill;
  DateTime _billDate = DateTime.now();
  DateTime _supplyDate = DateTime.now();
  Map<String, String> _errors = const {};

  @override
  void initState() {
    super.initState();
    for (final controller in [
      _dueDays,
      _rate,
      _placeState,
      _placeStateCode,
      _remark,
    ]) {
      controller.addListener(_markDirty);
    }
    _load();
  }

  @override
  void dispose() {
    for (final controller in [
      _dueDays,
      _rate,
      _placeState,
      _placeStateCode,
      _remark,
    ]) {
      controller
        ..removeListener(_markDirty)
        ..dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (_editing && !_loading && !_dirty) setState(() => _dirty = true);
  }

  Future<void> _load() async {
    try {
      Bill? bill;
      if (widget.billId != null) {
        bill = await ref.read(billRepositoryProvider).getById(widget.billId!);
      } else {
        final challan = await ref
            .read(challanRepositoryProvider)
            .getById(widget.challanId!);
        if (challan == null) throw StateError('The Challan was not found.');
        bill = await ref
            .read(billApplicationServiceProvider)
            .openOrCreateDraft(challan);
      }
      if (bill == null) throw StateError('The Bill was not found.');
      _bill = bill;
      _billDate = bill.billDate;
      _supplyDate = bill.supplyDate;
      _dueDays.text = '${bill.dueDays}';
      _rate.text = bill.rate?.formatted ?? '';
      _placeState.text = bill.placeOfSupplyState;
      _placeStateCode.text = bill.placeOfSupplyStateCode;
      _remark.text = bill.remark ?? '';
      if (bill.status == BillStatus.finalised) {
        await _resolveExistingPdf(bill);
        _editing = false;
      } else {
        _editing = true;
      }
    } on Object catch (error) {
      _loadError = error;
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _dirty = false;
        });
      }
    }
  }

  Future<void> _resolveExistingPdf(Bill bill) async {
    final verification = await _verifyCurrentPdf(bill);
    _latestPdfPath = verification.filePath;
    _pdfFailed = !verification.isUsable;
  }

  Future<PdfIntegrityResult> _verifyCurrentPdf(Bill bill) async {
    final record = await ref
        .read(billRepositoryProvider)
        .getCurrentPdf(bill.id);
    return ref
        .read(documentPdfStorageServiceProvider)
        .verifyCurrentPdf(
          kind: PdfDocumentKind.bill,
          financialYear: bill.financialYear,
          documentNumber: bill.documentNumber,
          currentRevision: bill.currentRevision,
          storedRevision: record?.revisionNumber,
          storedFilePath: record?.filePath,
          storedContentSha256: record?.contentSha256,
        );
  }

  BillDraft? _draft() {
    final dueDays = int.tryParse(_dueDays.text.trim());
    ExactRate? rate;
    if (_rate.text.trim().isNotEmpty) {
      try {
        rate = ExactRate.parse(_rate.text);
      } on FormatException {
        return null;
      }
    }
    if (dueDays == null) return null;
    return BillDraft(
      billDate: _billDate,
      supplyDate: _supplyDate,
      dueDays: dueDays,
      rate: rate,
      placeOfSupplyState: _placeState.text,
      placeOfSupplyStateCode: _placeStateCode.text,
      remark: _remark.text,
    );
  }

  Map<String, String> _validate({required bool finalise}) {
    final draft = _draft();
    if (draft == null) {
      final errors = <String, String>{};
      if (int.tryParse(_dueDays.text.trim()) == null) {
        errors['dueDays'] = 'Enter whole non-negative Due Days.';
      }
      if (_rate.text.trim().isNotEmpty) {
        try {
          ExactRate.parse(_rate.text);
        } on FormatException catch (error) {
          errors['rate'] = error.message;
        }
      } else if (finalise) {
        errors['rate'] = 'Rate is required before finalising the Bill.';
      }
      return errors;
    }
    final validation = ref.read(billValidationServiceProvider);
    final bill = _bill!;
    return finalise
        ? validation.validateForFinalisation(
            draft,
            gstRateBasisPoints: bill.quality.gstRateBasisPoints,
            sellerStateCode: bill.company.stateCode,
          )
        : validation.validateForSave(
            draft,
            gstRateBasisPoints: bill.quality.gstRateBasisPoints,
            sellerStateCode: bill.company.stateCode,
          );
  }

  void _editOrDone() {
    if (_saving || _printing) return;
    if (_editing) {
      final errors = _validate(finalise: true);
      setState(() => _errors = errors);
      if (errors.isNotEmpty) return;
      setState(() => _editing = false);
      return;
    }
    setState(() {
      _editing = true;
      if (_bill?.status == BillStatus.finalised) _dirty = true;
    });
  }

  Future<bool> _save({bool navigateToDetails = true}) async {
    if (_saving) return false;
    if (_pdfFailed && !_dirty && _bill?.status == BillStatus.finalised) {
      return _retryPdf();
    }
    final errors = _validate(finalise: true);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return false;
    final bill = _bill!;
    if (bill.status == BillStatus.finalised) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Save changes to finalised Bill?'),
          content: const Text(
            'The previous complete state will remain in the revision timeline '
            'and the Bill PDF will be regenerated.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      );
      if (confirmed != true) return false;
    }
    setState(() => _saving = true);
    try {
      final service = ref.read(billApplicationServiceProvider);
      final outcome = bill.status == BillStatus.finalised
          ? await service.saveEdit(bill.id, _draft()!)
          : await service.finalise(bill.id, _draft()!);
      if (!mounted) return false;
      final verification = await _verifyCurrentPdf(outcome.bill);
      if (!mounted) return false;
      setState(() {
        _bill = outcome.bill;
        _dirty = false;
        _editing = false;
        _pdfFailed = outcome.pdfError != null || !verification.isUsable;
        _latestPdfPath = verification.filePath;
      });
      _showPdfError(outcome.pdfError);
      if (navigateToDetails && mounted) {
        context.go('/bills/${outcome.bill.id}');
      }
      return true;
    } on BillValidationException catch (error) {
      if (mounted) setState(() => _errors = error.errors);
      return false;
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bill could not be saved: $error')),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showPdfError(Object? error) {
    if (error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'The Bill was saved, but PDF generation failed: $error. '
          'Use Retry PDF; the saved Bill and number are unchanged.',
        ),
      ),
    );
  }

  Future<bool> _retryPdf() async {
    final bill = _bill;
    if (_saving || bill == null || bill.status == BillStatus.draft) {
      return false;
    }
    setState(() => _saving = true);
    try {
      final outcome = await ref
          .read(billApplicationServiceProvider)
          .regeneratePdf(bill.id);
      if (!mounted) return false;
      final verification = await _verifyCurrentPdf(outcome.bill);
      if (!mounted) return false;
      setState(() {
        _bill = outcome.bill;
        _pdfFailed = outcome.pdfError != null || !verification.isUsable;
        _latestPdfPath = verification.filePath;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome.pdfGenerated
                ? 'Bill PDF saved successfully.'
                : 'PDF generation failed again. The Bill remains saved.',
          ),
        ),
      );
      return outcome.pdfGenerated && verification.isUsable;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _print() async {
    final bill = _bill;
    final path = _latestPdfPath;
    if (!_canPrint || bill == null || path == null) return;
    final verification = await _verifyCurrentPdf(bill);
    if (!verification.isUsable || verification.filePath == null) {
      if (!mounted) return;
      setState(() => _pdfFailed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PDF unavailable or stale. Use Retry PDF before printing.',
          ),
        ),
      );
      return;
    }
    setState(() => _printing = true);
    try {
      await ref
          .read(billPrintServiceProvider)
          .printPdf(bill, verification.filePath!);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bill could not be printed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _openPdf() async {
    final bill = _bill;
    final path = _latestPdfPath;
    if (_pdfFailed || bill == null || path == null) {
      if (!mounted) return;
      setState(() => _pdfFailed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF unavailable or stale. Use Retry PDF.'),
        ),
      );
      return;
    }
    final verification = await _verifyCurrentPdf(bill);
    if (!verification.isUsable || verification.filePath == null) {
      if (!mounted) return;
      setState(() => _pdfFailed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF unavailable or stale. Use Retry PDF.'),
        ),
      );
      return;
    }
    try {
      await ref
          .read(documentPdfStorageServiceProvider)
          .openPdf(verification.filePath!);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bill PDF could not be opened: $error')),
      );
    }
  }

  Future<void> _openFolder() async {
    final path = _latestPdfPath;
    if (path == null) return;
    try {
      await ref.read(documentPdfStorageServiceProvider).openFolder(path);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF folder could not be opened: $error')),
      );
    }
  }

  Future<void> _pickDate({required bool billDate}) async {
    if (!_editing) return;
    final current = billDate ? _billDate : _supplyDate;
    final selected = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      setState(() {
        if (billDate) {
          _billDate = selected;
        } else {
          _supplyDate = selected;
        }
        _dirty = true;
      });
    }
  }

  Future<bool> _confirmNavigation() async {
    if (!_dirty) return true;
    final decision = await promptUnsavedChanges(context);
    if (decision == UnsavedChangesDecision.save) {
      return _save(navigateToDetails: false);
    }
    if (decision == UnsavedChangesDecision.discard) {
      if (mounted) setState(() => _dirty = false);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && await _confirmNavigation() && context.mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            final bill = _bill;
            context.go(
              bill == null
                  ? '/transactions'
                  : '/transactions/${bill.challanId}',
            );
          }
        }
      },
      child: DesktopShell(
        selectedIndex: 0,
        title: _bill?.status == BillStatus.finalised ? 'Bill' : 'Bill Draft',
        onBeforeNavigate: _confirmNavigation,
        child: _loading
            ? const SpeedyLoadingState(message: 'Loading Bill\u2026')
            : _loadError != null
            ? SpeedyErrorState(
                title: 'Bill unavailable',
                message: '$_loadError',
                actionLabel: null,
              )
            : CallbackShortcuts(
                bindings: {
                  const SingleActivator(
                    LogicalKeyboardKey.keyS,
                    control: true,
                  ): () =>
                      _save(),
                  const SingleActivator(
                    LogicalKeyboardKey.keyP,
                    control: true,
                  ): () {
                    if (_canPrint) _print();
                  },
                  const SingleActivator(LogicalKeyboardKey.keyE, control: true):
                      _editOrDone,
                },
                child: Focus(autofocus: true, child: _content(context)),
              ),
      ),
    );
  }

  bool get _canPrint =>
      _bill?.status == BillStatus.finalised &&
      _taxSupported &&
      !_editing &&
      !_dirty &&
      !_pdfFailed &&
      !_saving &&
      !_printing &&
      _latestPdfPath != null;

  bool get _taxSupported {
    final bill = _bill;
    return bill != null &&
        const BillValidationService().validatePersistedTaxPolicy(bill).isEmpty;
  }

  DocumentSaveState get _saveState {
    if (_saving) return DocumentSaveState.saving;
    if (_pdfFailed && !_dirty) return DocumentSaveState.pdfFailed;
    if (_bill?.status == BillStatus.finalised && !_dirty && !_editing) {
      return DocumentSaveState.saved;
    }
    return DocumentSaveState.unsaved;
  }

  Widget _content(BuildContext context) {
    final bill = _bill!;
    if (bill.status == BillStatus.cancelled) {
      return const SpeedyErrorState(
        title: 'Bill cancelled',
        message: 'A cancelled Bill cannot be edited.',
        actionLabel: null,
      );
    }
    final draft = _draft();
    BillCalculation? calculation;
    String? taxPolicyError;
    final persistedTaxErrors = ref
        .read(billValidationServiceProvider)
        .validatePersistedTaxPolicy(bill);
    if (persistedTaxErrors.isNotEmpty) {
      taxPolicyError = persistedTaxErrors.values.join(' ');
    } else if (draft?.rate != null &&
        RegExp(r'^[0-9]{2}$').hasMatch(draft!.placeOfSupplyStateCode.trim())) {
      final taxErrors = ref
          .read(billValidationServiceProvider)
          .validateV1TaxPolicy(
            gstRateBasisPoints: bill.quality.gstRateBasisPoints,
            sellerStateCode: bill.company.stateCode,
            placeOfSupplyStateCode: draft.placeOfSupplyStateCode,
          );
      if (taxErrors.isEmpty) {
        try {
          calculation = ref
              .read(billCalculatorProvider)
              .calculate(
                totalMetresHundredths: bill.totalMetresHundredths,
                ratePaisePerMetre: draft.rate!.paisePerMetre,
                gstRateBasisPoints: bill.quality.gstRateBasisPoints,
                sellerStateCode: bill.company.stateCode,
                placeOfSupplyStateCode: draft.placeOfSupplyStateCode.trim(),
              );
        } on Object {
          calculation = null;
        }
      } else {
        taxPolicyError = taxErrors.values.join(' ');
      }
    }
    final content = Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 28, 28, 96),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SpeedyPageHeader(
                            title: 'Bill ${bill.documentNumber}',
                            subtitle:
                                'FY ${bill.financialYear} \u00b7 ${bill.party.partyName}',
                            actions: [_statusChip(bill)],
                          ),
                          const SizedBox(height: 20),
                          _section(
                            context,
                            'Linked Challan',
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _readOnly('Financial Year', bill.financialYear),
                                _readOnly('Bill No.', '${bill.documentNumber}'),
                                _readOnly(
                                  'Challan No.',
                                  '${bill.documentNumber}',
                                ),
                                _readOnly(
                                  'Party',
                                  bill.party.partyName,
                                  width: 300,
                                ),
                                _readOnly(
                                  'Broker',
                                  bill.broker.brokerName ??
                                      'Direct / No Broker',
                                  width: 300,
                                ),
                                _readOnly(
                                  'Quality',
                                  bill.quality.qualityName,
                                  width: 300,
                                ),
                                _readOnly('Total Taka', '${bill.totalTaka}'),
                                _readOnly(
                                  'Total Metres',
                                  bill.totalMetresFormatted,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _section(
                            context,
                            'Bill inputs',
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final width = constraints.maxWidth < 760
                                    ? constraints.maxWidth
                                    : (constraints.maxWidth - 24) / 3;
                                return Wrap(
                                  spacing: 12,
                                  runSpacing: 14,
                                  children: [
                                    _dateField(
                                      'Bill Date',
                                      _billDate,
                                      () => _pickDate(billDate: true),
                                      width,
                                    ),
                                    _dateField(
                                      'Supply Date',
                                      _supplyDate,
                                      () => _pickDate(billDate: false),
                                      width,
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: TextField(
                                        controller: _dueDays,
                                        enabled: _editing,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          labelText: 'Due Days',
                                          helperText: '0–3650 days',
                                          errorText: _errors['dueDays'],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: _derivedDueDate(
                                        draft?.dueDate ?? bill.dueDate,
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: TextField(
                                        controller: _rate,
                                        enabled: _editing,
                                        decoration: InputDecoration(
                                          labelText: 'Rate per metre',
                                          prefixText: 'Rs. ',
                                          errorText: _errors['rate'],
                                        ),
                                      ),
                                    ),
                                    _readOnly(
                                      'Place of Supply state',
                                      _placeState.text,
                                      width: width,
                                    ),
                                    _readOnly(
                                      'Place of Supply state code',
                                      _placeStateCode.text,
                                      width: width,
                                    ),
                                    SizedBox(
                                      width: constraints.maxWidth,
                                      child: TextField(
                                        key: const Key('bill-remark-field'),
                                        controller: _remark,
                                        enabled: _editing,
                                        maxLength: BillValidationService
                                            .maximumRemarkLength,
                                        maxLines: 4,
                                        decoration: InputDecoration(
                                          labelText: 'Bill Remark (optional)',
                                          hintText: 'Add a Bill-specific note',
                                          alignLabelWithHint: true,
                                          errorText: _errors['remark'],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          _calculationCard(
                            context,
                            bill,
                            calculation,
                            taxPolicyError: taxPolicyError,
                          ),
                          if (bill.status == BillStatus.finalised &&
                              _taxSupported &&
                              _latestPdfPath != null) ...[
                            const SizedBox(height: 18),
                            _pdfPathPanel(context),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: SpeedySpacing.lg,
                bottom: SpeedySpacing.md,
                child: DocumentEditFab(
                  editing: _editing,
                  onPressed: _saving ? null : _editOrDone,
                ),
              ),
            ],
          ),
        ),
        DocumentActionBar(
          editing: _editing,
          saveState: _saveState,
          printSemanticLabel: 'Print Bill',
          onEditDone: _saving ? null : _editOrDone,
          showEditControl: false,
          unsavedSaveLabel: bill.isDraft ? 'Finalise Bill' : 'Save',
          onSave: _saveState == DocumentSaveState.saved || _saving
              ? null
              : () => _save(),
          onPrint: _canPrint ? _print : null,
          printing: _printing,
        ),
      ],
    );
    return DesktopBreadcrumbOverride(
      segments: ['Transactions', 'Bill ${bill.documentNumber}', 'Edit'],
      child: content,
    );
  }

  Widget _statusChip(Bill bill) {
    if (_pdfFailed && !_dirty) {
      return const SpeedyStatusChip(
        label: 'PDF unavailable',
        kind: SpeedyStatusKind.error,
      );
    }
    if (_editing) {
      return SpeedyStatusChip(
        label: bill.isDraft
            ? 'Draft \u00b7 Editing'
            : 'Finalised \u00b7 Editing',
        kind: SpeedyStatusKind.warning,
      );
    }
    return SpeedyStatusChip(
      label: bill.status.label,
      kind: bill.isDraft ? SpeedyStatusKind.info : SpeedyStatusKind.success,
    );
  }

  Widget _derivedDueDate(DateTime value) {
    return Semantics(
      label: 'Due Date, calculated from Bill Date and Due Days',
      readOnly: true,
      child: DecoratedBox(
        key: const Key('bill-derived-due-date'),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(SpeedyRadii.control),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpeedySpacing.sm,
            vertical: SpeedySpacing.xs,
          ),
          child: Row(
            children: [
              const Icon(Icons.calculate_outlined, size: 18),
              const SizedBox(width: SpeedySpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Due Date \u00b7 Calculated',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: SpeedySpacing.xxs),
                    Text(DateFormat('dd MMM yyyy').format(value)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pdfPathPanel(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(
              _pdfFailed ? Icons.error_outline : Icons.picture_as_pdf_outlined,
              size: 20,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                _pdfFailed
                    ? 'Latest PDF is unavailable. Use Retry PDF.'
                    : 'PDF: $_latestPdfPath',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!_pdfFailed)
              TextButton.icon(
                onPressed: _openPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Open PDF'),
              ),
            TextButton.icon(
              onPressed: _openFolder,
              icon: const Icon(Icons.folder_open_outlined),
              label: const Text('Open Folder'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, Widget child) =>
      SpeedySection(title: title, child: child);

  Widget _readOnly(String label, String value, {double width = 180}) =>
      SizedBox(
        width: width,
        child: Builder(
          builder: (context) => DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(SpeedyRadii.control),
            ),
            child: Padding(
              padding: const EdgeInsets.all(SpeedySpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: SpeedySpacing.xxs),
                  Text(value, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _dateField(
    String label,
    DateTime value,
    VoidCallback onTap,
    double width,
  ) => SizedBox(
    width: width,
    child: InkWell(
      onTap: _editing ? onTap : null,
      mouseCursor: _editing
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          enabled: _editing,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(DateFormat('dd MMM yyyy').format(value)),
      ),
    ),
  );

  Widget _calculationCard(
    BuildContext context,
    Bill bill,
    BillCalculation? calculation, {
    String? taxPolicyError,
  }) {
    if (calculation == null) {
      return SpeedyInlineFeedback(
        title: taxPolicyError == null
            ? 'Calculation preview'
            : 'Calculation unavailable',
        message:
            taxPolicyError ??
            'Enter a valid Rate to preview the exact Bill calculation.',
        tone: taxPolicyError == null
            ? SpeedyFeedbackTone.info
            : SpeedyFeedbackTone.error,
      );
    }
    final values = <({String label, String value, bool strong})>[
      (label: 'Total Taka', value: '${bill.totalTaka}', strong: false),
      (label: 'Total Metres', value: bill.totalMetresFormatted, strong: false),
      (
        label: 'Rate',
        value: 'Rs. ${bill.rate?.formatted ?? _rate.text}',
        strong: false,
      ),
      (
        label: 'Taxable Amount',
        value: 'Rs. ${formatPaise(calculation.taxableAmountPaise)}',
        strong: false,
      ),
      (
        label: 'CGST 2.5%',
        value: 'Rs. ${formatPaise(calculation.cgstPaise)}',
        strong: false,
      ),
      (
        label: 'SGST 2.5%',
        value: 'Rs. ${formatPaise(calculation.sgstPaise)}',
        strong: false,
      ),
      (
        label: 'Final Bill Amount',
        value: 'Rs. ${formatPaise(calculation.finalAmountPaise)}',
        strong: true,
      ),
    ];
    return SpeedySection(
      title: 'Calculation Summary',
      subtitle: 'GST is fixed at CGST 2.5% + SGST 2.5%.',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < SpeedyLayout.compactBreakpoint
              ? constraints.maxWidth
              : (constraints.maxWidth - SpeedySpacing.md) / 2;
          return Wrap(
            spacing: SpeedySpacing.md,
            runSpacing: SpeedySpacing.sm,
            children: [
              for (final value in values)
                SizedBox(
                  width: width,
                  child: _calculationValue(
                    context,
                    value.label,
                    value.value,
                    strong: value.strong,
                  ),
                ),
              SizedBox(
                width: constraints.maxWidth,
                child: Text(
                  calculation.amountInWords,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _calculationValue(
    BuildContext context,
    String label,
    String value, {
    bool strong = false,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: strong
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(SpeedyRadii.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SpeedySpacing.sm),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: SpeedySpacing.sm,
          children: [
            Text(label),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: strong
                    ? SpeedyTypography.bold
                    : SpeedyTypography.semiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
