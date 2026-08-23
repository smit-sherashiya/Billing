import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/dates/indian_financial_year.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../core/services/document_pdf_storage_service.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/document_action_bar.dart';
import '../../../shared/presentation/unsaved_changes_guard.dart';
import '../../bills/domain/bill.dart';
import '../../broker_master/domain/broker.dart';
import '../../party_master/domain/party.dart';
import '../../quality_master/domain/quality.dart';
import '../../quality_master/presentation/quality_master_screen.dart';
import '../domain/challan.dart';
import '../domain/challan_validation_service.dart';

class ChallanEditorScreen extends ConsumerStatefulWidget {
  const ChallanEditorScreen({super.key, this.partyId, this.challanId});

  final int? partyId;
  final int? challanId;

  bool get isEditing => challanId != null;

  @override
  ConsumerState<ChallanEditorScreen> createState() =>
      _ChallanEditorScreenState();
}

class _ChallanEditorScreenState extends ConsumerState<ChallanEditorScreen> {
  final _declaration = TextEditingController(text: defaultChallanDeclaration);
  final _remarks = TextEditingController();
  final _rows = <_TakaRowController>[];
  late final String _saveToken;
  bool _loading = true;
  bool _saving = false;
  bool _printing = false;
  bool _openingBill = false;
  bool _editing = true;
  bool _dirty = false;
  bool _pdfFailed = false;
  Object? _loadError;
  String? _latestPdfPath;
  Map<String, String> _errors = const {};
  DateTime _date = DateTime.now();
  Challan? _existing;
  Bill? _linkedBill;
  List<Party> _parties = const [];
  List<Broker> _brokers = const [];
  List<Quality> _qualities = const [];
  int? _partyId;
  int _brokerId = 0;
  int? _qualityId;

  @override
  void initState() {
    super.initState();
    _saveToken =
        '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';
    _declaration.addListener(_markDirty);
    _remarks.addListener(_markDirty);
    _load();
  }

  @override
  void dispose() {
    _declaration
      ..removeListener(_markDirty)
      ..dispose();
    _remarks
      ..removeListener(_markDirty)
      ..dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final partyRepository = ref.read(partyRepositoryProvider);
      final brokerRepository = ref.read(brokerRepositoryProvider);
      final qualityRepository = ref.read(qualityRepositoryProvider);
      final results = await Future.wait([
        partyRepository.list(status: ActiveStatusFilter.active),
        brokerRepository.list(status: ActiveStatusFilter.active),
        qualityRepository.list(status: ActiveStatusFilter.active),
      ]);
      _parties = results[0] as List<Party>;
      _brokers = results[1] as List<Broker>;
      _qualities = results[2] as List<Quality>;

      if (widget.isEditing) {
        _existing = await ref
            .read(challanRepositoryProvider)
            .getById(widget.challanId!);
        final existing = _existing;
        if (existing == null) {
          throw StateError('The Challan could not be found.');
        }
        _date = existing.challanDate.toLocal();
        _partyId = existing.partyId;
        _brokerId = existing.broker.brokerId ?? 0;
        _qualityId = existing.quality.qualityId;
        _declaration.text = existing.declaration;
        _remarks.text = existing.remarks ?? '';
        if (_partyId != null &&
            !_parties.any((party) => party.id == _partyId)) {
          final party = await partyRepository.getById(_partyId!);
          if (party != null) _parties = [..._parties, party];
        }
        if (_brokerId != 0 &&
            !_brokers.any((broker) => broker.id == _brokerId)) {
          final broker = await brokerRepository.getById(_brokerId);
          if (broker != null) _brokers = [..._brokers, broker];
        }
        if (!_qualities.any((quality) => quality.id == _qualityId)) {
          final quality = await qualityRepository.getById(_qualityId!);
          if (quality != null) _qualities = [..._qualities, quality];
        }
        for (final entry in existing.takaEntries) {
          _addRow(
            takaNumber: entry.takaNumber,
            metres: entry.metres.formatted,
            markDirty: false,
          );
        }
        _linkedBill = await ref
            .read(billRepositoryProvider)
            .getByChallanId(existing.id);
        await _resolveExistingPdf(existing);
        _editing = false;
      } else {
        final selected = await partyRepository.getById(widget.partyId!);
        if (selected == null) {
          throw StateError(
            'Select an existing Party before creating a Challan.',
          );
        }
        _partyId = selected.id;
        if (!_parties.any((party) => party.id == selected.id)) {
          _parties = [..._parties, selected];
        }
        if (_qualities.length == 1) {
          _qualityId = _qualities.single.id;
        }
        _addRow(markDirty: false);
        _editing = true;
      }
      _dirty = !widget.isEditing;
    } on Object catch (error) {
      _loadError = error;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _markDirty() {
    if (_editing && !_loading && mounted && !_dirty) {
      setState(() => _dirty = true);
    }
  }

  Future<void> _resolveExistingPdf(Challan challan) async {
    final verification = await _verifyCurrentPdf(challan);
    _latestPdfPath = verification.filePath;
    _pdfFailed = !verification.isUsable;
  }

  Future<PdfIntegrityResult> _verifyCurrentPdf(Challan challan) async {
    final record = await ref
        .read(challanRepositoryProvider)
        .getCurrentPdf(challan.id);
    return ref
        .read(documentPdfStorageServiceProvider)
        .verifyCurrentPdf(
          kind: PdfDocumentKind.challan,
          financialYear: challan.financialYear,
          documentNumber: challan.documentNumber,
          currentRevision: challan.currentRevision,
          storedRevision: record?.revisionNumber,
          storedFilePath: record?.filePath,
          storedContentSha256: record?.contentSha256,
        );
  }

  void _addRow({
    String takaNumber = '',
    String metres = '',
    bool markDirty = true,
  }) {
    if (_rows.length >= ChallanValidationService.maximumTakaEntries) return;
    final row = _TakaRowController(
      takaNumber: takaNumber,
      metres: metres,
      onChanged: _markDirty,
    );
    setState(() {
      _rows.add(row);
      if (markDirty) _dirty = true;
    });
  }

  void _removeRow(int index) {
    if (_rows.length == 1) return;
    final removed = _rows.removeAt(index);
    removed.dispose();
    setState(() => _dirty = true);
  }

  Future<bool> _confirmNavigation() async {
    if (!_dirty) return true;
    final decision = await promptUnsavedChanges(context);
    if (decision == UnsavedChangesDecision.save) return _save();
    if (decision == UnsavedChangesDecision.discard) {
      if (mounted) setState(() => _dirty = false);
      return true;
    }
    return false;
  }

  Future<void> _selectDate() async {
    if (!_editing) return;
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      setState(() {
        _date = selected;
        _dirty = true;
      });
    }
  }

  Future<void> _quickAddQuality() async {
    if (!_editing) return;
    if (await showQualityEditorDialog(context) && mounted) {
      final qualities = await ref
          .read(qualityRepositoryProvider)
          .list(status: ActiveStatusFilter.active);
      if (mounted) {
        setState(() {
          _qualities = qualities;
          if (qualities.length == 1) _qualityId = qualities.single.id;
        });
      }
    }
  }

  ChallanDraft? _buildDraft() {
    final profile = ref.read(appCoordinatorProvider).activeProfile;
    final party = _parties.where((item) => item.id == _partyId).firstOrNull;
    final quality = _qualities
        .where((item) => item.id == _qualityId)
        .firstOrNull;
    final broker = _brokerId == 0
        ? null
        : _brokers.where((item) => item.id == _brokerId).firstOrNull;
    final errors = <String, String>{};
    final entries = <ChallanTakaEntry>[];
    for (var index = 0; index < _rows.length; index++) {
      final row = _rows[index];
      final taka = row.taka.text.trim();
      if (taka.isEmpty) errors['taka.$index'] = 'Required';
      try {
        final metres = Metres.parse(row.metres.text);
        entries.add(
          ChallanTakaEntry(
            serialNumber: index + 1,
            takaNumber: taka,
            metres: metres,
          ),
        );
      } on FormatException catch (error) {
        errors['metres.$index'] = error.message;
      }
    }
    if (profile == null) errors['profile'] = 'Business profile is unavailable.';
    if (party == null) errors['party'] = 'Select a party.';
    if (quality == null) errors['quality'] = 'Select a quality.';
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return null;
    }
    final draft = ChallanDraft(
      financialYear:
          _existing?.financialYear ?? IndianFinancialYear.fromDate(_date),
      challanDate: _date,
      company: _existing?.company ?? CompanySnapshot.fromProfile(profile!),
      partyId: party!.id,
      party: PartySnapshot.fromParty(party),
      broker: broker == null
          ? BrokerSnapshot.direct()
          : BrokerSnapshot.fromBroker(broker),
      quality: QualitySnapshot.fromQuality(quality!),
      takaEntries: entries,
      declaration: _declaration.text,
      remarks: _remarks.text,
    );
    final validation = ref
        .read(challanValidationServiceProvider)
        .validate(draft);
    setState(() => _errors = validation);
    return validation.isEmpty ? draft : null;
  }

  void _editOrDone() {
    if (_saving || _printing || _openingBill) return;
    if (_editing) {
      if (_buildDraft() == null) return;
      setState(() => _editing = false);
      return;
    }
    setState(() {
      _editing = true;
      if (_existing != null) _dirty = true;
    });
  }

  Future<bool> _save() async {
    if (_saving) return false;
    final wasNewFromParty = _existing == null && widget.partyId != null;
    if (_pdfFailed && !_dirty && _existing != null) {
      return _retryPdf();
    }
    final draft = _buildDraft();
    if (draft == null) return false;
    if (_existing != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Save Challan changes?'),
          content: Text(
            'Challan ${_existing!.documentNumber} will keep its number and '
            'a revision will be recorded.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Review'),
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
      final service = ref.read(challanApplicationServiceProvider);
      final outcome = _existing != null
          ? await service.saveEdit(_existing!.id, draft)
          : await service.saveNew(draft, saveToken: _saveToken);
      if (!mounted) return false;
      final linkedBill = await ref
          .read(billRepositoryProvider)
          .getByChallanId(outcome.challan.id);
      final verification = await _verifyCurrentPdf(outcome.challan);
      if (!mounted) return false;
      setState(() {
        _existing = outcome.challan;
        _linkedBill = linkedBill;
        _dirty = false;
        _editing = false;
        _pdfFailed = outcome.pdfError != null || !verification.isUsable;
        _latestPdfPath = verification.filePath;
      });
      if (_pdfFailed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Challan saved, but its PDF could not be generated. '
              'Use Retry PDF; the saved Challan and number are unchanged.',
            ),
          ),
        );
      }
      if (outcome.linkedBillPdfError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Shared Bill data was updated, but its PDF could not be '
              'regenerated. Use Regenerate PDF from Bill Details.',
            ),
          ),
        );
      }
      if (wasNewFromParty && mounted) {
        context.replace('/challans/${outcome.challan.id}/edit');
      }
      return true;
    } on ChallanValidationException catch (error) {
      if (mounted) setState(() => _errors = error.errors);
      return false;
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Challan could not be saved: $error')),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _retryPdf() async {
    if (_saving || _existing == null) return false;
    setState(() => _saving = true);
    try {
      final outcome = await ref
          .read(challanApplicationServiceProvider)
          .regeneratePdf(_existing!.id);
      if (!mounted) return false;
      final verification = await _verifyCurrentPdf(outcome.challan);
      if (!mounted) return false;
      setState(() {
        _existing = outcome.challan;
        _pdfFailed = outcome.pdfError != null || !verification.isUsable;
        _latestPdfPath = verification.filePath;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome.pdfGenerated
                ? 'Challan PDF saved successfully.'
                : 'PDF generation failed again. The Challan remains saved.',
          ),
        ),
      );
      return outcome.pdfGenerated && verification.isUsable;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _print() async {
    final challan = _existing;
    final path = _latestPdfPath;
    if (_printing ||
        challan == null ||
        path == null ||
        _editing ||
        _dirty ||
        _pdfFailed) {
      return;
    }
    final verification = await _verifyCurrentPdf(challan);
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
          .read(challanPrintServiceProvider)
          .printPdf(challan, verification.filePath!);
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Challan could not be printed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Future<void> _openPdf() async {
    final challan = _existing;
    final path = _latestPdfPath;
    if (_pdfFailed || challan == null || path == null) {
      if (!mounted) return;
      setState(() => _pdfFailed = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF unavailable or stale. Use Retry PDF.'),
        ),
      );
      return;
    }
    final verification = await _verifyCurrentPdf(challan);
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
        SnackBar(content: Text('Challan PDF could not be opened: $error')),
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

  Future<void> _openBill() async {
    final challan = _existing;
    if (_openingBill ||
        challan == null ||
        _editing ||
        _dirty ||
        _pdfFailed ||
        _latestPdfPath == null) {
      return;
    }
    setState(() => _openingBill = true);
    try {
      final existingBill =
          _linkedBill ??
          await ref.read(billRepositoryProvider).getByChallanId(challan.id);
      if (!mounted) return;
      if (existingBill == null) {
        context.pushReplacement('/challans/${challan.id}/bill');
      } else {
        context.pushReplacement('/bills/${existingBill.id}/edit');
      }
    } finally {
      if (mounted) setState(() => _openingBill = false);
    }
  }

  int get _validTotalHundredths {
    var total = 0;
    for (final row in _rows) {
      try {
        total += Metres.parse(row.metres.text).hundredths;
      } on FormatException {
        // Invalid rows are reported beside the field.
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _confirmNavigation() && context.mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(
              _existing != null
                  ? '/challans/${_existing!.id}'
                  : '/parties/${widget.partyId}',
            );
          }
        }
      },
      child: DesktopShell(
        selectedIndex: widget.partyId != null && widget.challanId == null
            ? 1
            : 0,
        title: _existing != null ? 'Challan' : 'Create Challan',
        onBeforeNavigate: _confirmNavigation,
        child: _loading
            ? const SpeedyLoadingState(message: 'Loading Challan\u2026')
            : _loadError != null
            ? SpeedyErrorState(
                title: 'Challan form unavailable',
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
      _existing != null &&
      !_editing &&
      !_dirty &&
      !_pdfFailed &&
      !_saving &&
      !_printing &&
      _latestPdfPath != null;

  DocumentSaveState get _saveState {
    if (_saving) return DocumentSaveState.saving;
    if (_pdfFailed && !_dirty) return DocumentSaveState.pdfFailed;
    if (_existing != null && !_dirty && !_editing) {
      return DocumentSaveState.saved;
    }
    return DocumentSaveState.unsaved;
  }

  Widget _content(BuildContext context) {
    final financialYear =
        _existing?.financialYear ?? IndianFinancialYear.fromDate(_date);
    final content = Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  child: SpeedyResponsiveContainer(
                    maxWidth: SpeedyLayout.contentWidth,
                    padding: const EdgeInsets.fromLTRB(
                      SpeedySpacing.lg,
                      SpeedySpacing.lg,
                      SpeedySpacing.lg,
                      96,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SpeedyPageHeader(
                          title: _existing != null
                              ? 'Challan ${_existing!.documentNumber}'
                              : 'New Challan',
                          subtitle: _existing == null
                              ? 'FY $financialYear \u00b7 Number assigned on Save'
                              : 'FY $financialYear \u00b7 ${_existing!.party.partyName}',
                          actions: [_statusChip()],
                        ),
                        const SizedBox(height: SpeedySpacing.lg),
                        SurfacePanel(
                          child: LayoutBuilder(
                            builder: (context, constraints) =>
                                _documentFields(constraints.maxWidth),
                          ),
                        ),
                        const SizedBox(height: SpeedySpacing.lg),
                        _takaEntryArea(context),
                        const SizedBox(height: SpeedySpacing.lg),
                        SurfacePanel(
                          child: Column(
                            children: [
                              TextField(
                                controller: _declaration,
                                enabled: _editing,
                                minLines: 1,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: 'Declaration',
                                  hintText: defaultChallanDeclaration,
                                  errorText: _errors['declaration'],
                                ),
                              ),
                              const SizedBox(height: SpeedySpacing.sm),
                              TextField(
                                controller: _remarks,
                                enabled: _editing,
                                minLines: 2,
                                maxLines: 3,
                                maxLength: ChallanValidationService
                                    .maximumRemarksLength,
                                decoration: InputDecoration(
                                  labelText: 'Challan Remark (optional)',
                                  hintText: 'Add a Challan-specific note',
                                  alignLabelWithHint: true,
                                  errorText: _errors['remarks'],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_existing != null && _latestPdfPath != null) ...[
                          const SizedBox(height: SpeedySpacing.md),
                          _pdfPathPanel(context),
                        ],
                      ],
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
          printSemanticLabel: 'Print Challan',
          onEditDone: _saving ? null : _editOrDone,
          showEditControl: false,
          onSave: _saveState == DocumentSaveState.saved || _saving
              ? null
              : () => _save(),
          onPrint: _canPrint ? _print : null,
          printing: _printing,
          trailingActionLabel: _linkedBill == null
              ? 'Generate Bill'
              : 'Open Bill',
          trailingActionEnabled:
              _canPrint &&
              _existing!.status != ChallanStatus.cancelled &&
              !_openingBill,
          trailingActionWorking: _openingBill,
          onTrailingAction: _openBill,
        ),
      ],
    );
    final challan = _existing;
    if (challan == null) return content;
    return DesktopBreadcrumbOverride(
      segments: ['Transactions', 'Challan ${challan.documentNumber}', 'Edit'],
      child: content,
    );
  }

  Widget _statusChip() {
    if (_existing?.status == ChallanStatus.cancelled) {
      return const SpeedyStatusChip(
        label: 'Cancelled',
        kind: SpeedyStatusKind.error,
      );
    }
    if (_editing) {
      return SpeedyStatusChip(
        label: _dirty ? 'Editing \u00b7 Unsaved' : 'Editing',
        kind: SpeedyStatusKind.warning,
      );
    }
    if (_pdfFailed) {
      return const SpeedyStatusChip(
        label: 'PDF unavailable',
        kind: SpeedyStatusKind.error,
      );
    }
    return SpeedyStatusChip(
      label: _existing == null ? 'Draft' : 'Saved',
      kind: _existing == null
          ? SpeedyStatusKind.info
          : SpeedyStatusKind.success,
    );
  }

  Widget _documentFields(double width) {
    final fields = <Widget>[
      _partySelector(width),
      _brokerSelector(width),
      _qualitySelector(width),
      InkWell(
        onTap: _editing ? _selectDate : null,
        mouseCursor: _editing
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Challan Date',
            enabled: _editing,
            errorText: _errors['challanDate'],
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(DateFormat('dd MMM yyyy').format(_date)),
        ),
      ),
    ];
    if (width < SpeedyLayout.compactBreakpoint) {
      return Column(
        children: [
          for (final field in fields) ...[
            field,
            if (field != fields.last) const SizedBox(height: SpeedySpacing.sm),
          ],
        ],
      );
    }
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields[0]),
            const SizedBox(width: SpeedySpacing.sm),
            Expanded(child: fields[1]),
          ],
        ),
        const SizedBox(height: SpeedySpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields[2]),
            const SizedBox(width: SpeedySpacing.sm),
            Expanded(child: fields[3]),
          ],
        ),
      ],
    );
  }

  Widget _takaEntryArea(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Taka Entries',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: SpeedySpacing.xxs),
                  Text(
                    '${_rows.length} / ${ChallanValidationService.maximumTakaEntries} rows',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed:
                  !_editing ||
                      _rows.length >=
                          ChallanValidationService.maximumTakaEntries
                  ? null
                  : _addRow,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Row'),
            ),
          ],
        ),
        if (_errors['takaEntries'] != null) ...[
          const SizedBox(height: SpeedySpacing.xs),
          Text(
            _errors['takaEntries']!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: SpeedySpacing.xs),
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: max(constraints.maxWidth, 540),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                  borderRadius: BorderRadius.circular(SpeedyRadii.card),
                ),
                child: Column(
                  children: [
                    _takaHeader(context),
                    for (var index = 0; index < _rows.length; index++)
                      _takaRow(context, index),
                    _takaTotals(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _takaHeader(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SpeedyRadii.card),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SpeedySpacing.xs,
          vertical: SpeedySpacing.xs,
        ),
        child: Row(
          children: [
            SizedBox(width: 48, child: Text('Row', style: style)),
            Expanded(child: Text('Taka No.', style: style)),
            const SizedBox(width: SpeedySpacing.sm),
            SizedBox(width: 180, child: Text('Metres', style: style)),
            const SizedBox(width: 44),
          ],
        ),
      ),
    );
  }

  Widget _takaTotals(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.titleSmall?.copyWith(fontWeight: SpeedyTypography.semiBold);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(SpeedyRadii.card),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SpeedySpacing.md,
          vertical: SpeedySpacing.sm,
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: SpeedySpacing.lg,
          runSpacing: SpeedySpacing.xs,
          children: [
            Text('Total Taka  ${_rows.length}', style: style),
            Text(
              'Total Metres  ${_formatHundredths(_validTotalHundredths)}',
              style: style,
            ),
          ],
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

  Widget _readOnlyField(String label, String value) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Text(value),
    );
  }

  Widget _partySelector(double availableWidth) {
    if (_existing == null) {
      final party = _parties.firstWhere((item) => item.id == _partyId);
      return _readOnlyField('Selected party', party.details.partyName);
    }
    return DropdownMenu<int>(
      enabled: _editing,
      width: availableWidth < 760 ? availableWidth : null,
      expandedInsets: EdgeInsets.zero,
      enableFilter: true,
      enableSearch: true,
      initialSelection: _partyId,
      label: const Text('Party'),
      errorText: _errors['party'],
      dropdownMenuEntries: _parties
          .map(
            (party) => DropdownMenuEntry(
              value: party.id,
              label: party.details.partyName,
            ),
          )
          .toList(),
      onSelected: (value) => setState(() {
        _partyId = value;
        _dirty = true;
      }),
    );
  }

  Widget _brokerSelector(double availableWidth) {
    return DropdownMenu<int>(
      enabled: _editing,
      width: availableWidth < 760 ? availableWidth : null,
      expandedInsets: EdgeInsets.zero,
      enableFilter: true,
      enableSearch: true,
      initialSelection: _brokerId,
      label: const Text('Broker'),
      dropdownMenuEntries: [
        const DropdownMenuEntry(value: 0, label: 'Direct / No Broker'),
        ..._brokers.map(
          (broker) => DropdownMenuEntry(
            value: broker.id,
            label: broker.details.brokerName,
          ),
        ),
      ],
      onSelected: (value) => setState(() {
        _brokerId = value ?? 0;
        _dirty = true;
      }),
    );
  }

  Widget _qualitySelector(double availableWidth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownMenu<int>(
          enabled: _editing,
          width: availableWidth < 760 ? availableWidth : null,
          expandedInsets: EdgeInsets.zero,
          enableFilter: true,
          enableSearch: true,
          initialSelection: _qualityId,
          label: const Text('Quality'),
          errorText: _errors['quality'],
          dropdownMenuEntries: _qualities
              .map(
                (quality) => DropdownMenuEntry(
                  value: quality.id,
                  label: quality.details.qualityName,
                ),
              )
              .toList(),
          onSelected: (value) => setState(() {
            _qualityId = value;
            _dirty = true;
          }),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _editing ? _quickAddQuality : null,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add new Quality'),
          ),
        ),
      ],
    );
  }

  Widget _takaRow(BuildContext context, int index) {
    final row = _rows[index];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SpeedySpacing.xs,
          vertical: SpeedySpacing.xxs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              height: SpeedyLayout.controlHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${index + 1}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
            Expanded(
              child: TextField(
                key: Key('challan-taka-$index'),
                controller: row.taka,
                enabled: _editing,
                focusNode: row.takaFocus,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => row.metresFocus.requestFocus(),
                decoration: InputDecoration(
                  labelText: 'Taka No.',
                  hintText: 'e.g. 0001',
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  isDense: true,
                  errorText: _errors['taka.$index'],
                ),
              ),
            ),
            const SizedBox(width: SpeedySpacing.sm),
            SizedBox(
              width: 180,
              child: TextField(
                key: Key('challan-metres-$index'),
                controller: row.metres,
                enabled: _editing,
                focusNode: row.metresFocus,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'^[0-9]*\.?[0-9]{0,2}$'),
                  ),
                ],
                textInputAction: index == _rows.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                onSubmitted: (_) {
                  if (index + 1 < _rows.length) {
                    _rows[index + 1].takaFocus.requestFocus();
                  } else if (_rows.length <
                      ChallanValidationService.maximumTakaEntries) {
                    _addRow();
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _rows.last.takaFocus.requestFocus(),
                    );
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Metres',
                  hintText: '0.00',
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  isDense: true,
                  errorText: _errors['metres.$index'],
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: IconButton(
                tooltip: 'Remove row ${index + 1}',
                onPressed: !_editing || _rows.length == 1
                    ? null
                    : () => _removeRow(index),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatHundredths(int value) {
    if (value == 0) return '0';
    return Metres.fromHundredths(value).formatted;
  }
}

class _TakaRowController {
  _TakaRowController({
    required String takaNumber,
    required String metres,
    required VoidCallback onChanged,
  }) : taka = TextEditingController(text: takaNumber),
       metres = TextEditingController(text: metres),
       _onChanged = onChanged {
    taka.addListener(_onChanged);
    this.metres.addListener(_onChanged);
  }

  final TextEditingController taka;
  final TextEditingController metres;
  final FocusNode takaFocus = FocusNode();
  final FocusNode metresFocus = FocusNode();
  final VoidCallback _onChanged;

  void dispose() {
    taka
      ..removeListener(_onChanged)
      ..dispose();
    metres
      ..removeListener(_onChanged)
      ..dispose();
    takaFocus.dispose();
    metresFocus.dispose();
  }
}
