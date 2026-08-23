import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/services/document_pdf_storage_service.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../domain/bill.dart';
import '../domain/bill_calculator.dart';
import '../domain/bill_validation_service.dart';

class BillDetailsScreen extends ConsumerStatefulWidget {
  const BillDetailsScreen({required this.billId, super.key});

  final int billId;

  @override
  ConsumerState<BillDetailsScreen> createState() => _BillDetailsScreenState();
}

class _BillDocumentOutputGroup extends StatelessWidget {
  const _BillDocumentOutputGroup({
    required this.onOpen,
    required this.onOpenFolder,
    required this.onPrint,
  });

  final VoidCallback? onOpen;
  final VoidCallback? onOpenFolder;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const Key('bill-document-output-actions'),
    decoration: BoxDecoration(
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      borderRadius: BorderRadius.circular(SpeedyRadii.control),
    ),
    child: Wrap(
      spacing: 0,
      children: [
        TextButton.icon(
          onPressed: onOpen,
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('Open PDF'),
        ),
        TextButton.icon(
          onPressed: onOpenFolder,
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: const Text('Open Folder'),
        ),
        TextButton.icon(
          onPressed: onPrint,
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('Print'),
        ),
      ],
    ),
  );
}

class _BillDetailsScreenState extends ConsumerState<BillDetailsScreen> {
  late Future<Bill?> _bill;
  late Future<List<BillRevision>> _revisions;
  bool _canonicalPdfExists = false;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _bill = _loadBill();
    _revisions = ref.read(billRepositoryProvider).listRevisions(widget.billId);
  }

  Future<Bill?> _loadBill() async {
    final bill = await ref.read(billRepositoryProvider).getById(widget.billId);
    if (bill == null || bill.isDraft) {
      _canonicalPdfExists = false;
      return bill;
    }
    final verification = await _verifyBillPdf(bill);
    _canonicalPdfExists = verification.isUsable;
    return bill;
  }

  Future<void> _regenerate() async {
    setState(() => _working = true);
    try {
      final outcome = await ref
          .read(billApplicationServiceProvider)
          .regeneratePdf(widget.billId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome.pdfGenerated
                ? 'Bill PDF regenerated.'
                : 'Bill remains saved, but PDF generation failed: '
                      '${outcome.pdfError}',
          ),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bill PDF regeneration failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _reload();
        });
      }
    }
  }

  Future<void> _edit(Bill bill) async {
    await context.push<Object?>('/bills/${bill.id}/edit');
    if (mounted) setState(_reload);
  }

  Future<void> _print(Bill bill) async {
    final taxErrors = const BillValidationService().validatePersistedTaxPolicy(
      bill,
    );
    if (taxErrors.isNotEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(taxErrors.values.join(' '))));
      return;
    }
    final verification = await _verifyBillPdf(bill);
    final path = verification.filePath;
    if (!verification.isUsable || path == null) {
      if (!mounted) return;
      setState(() => _canonicalPdfExists = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PDF unavailable or stale. Regenerate the Bill PDF before printing.',
          ),
        ),
      );
      return;
    }
    await ref.read(billPrintServiceProvider).printPdf(bill, path);
  }

  Future<void> _openPdf(Bill bill) async {
    final verification = await _verifyBillPdf(bill);
    final path = verification.filePath;
    if (!verification.isUsable || path == null) {
      if (!mounted) return;
      setState(() => _canonicalPdfExists = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF unavailable or stale. Regenerate the Bill PDF.'),
        ),
      );
      return;
    }
    try {
      await ref.read(documentPdfStorageServiceProvider).openPdf(path);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the Bill PDF: $error')),
      );
    }
  }

  Future<PdfIntegrityResult> _verifyBillPdf(Bill bill) async {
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

  Future<void> _openFolder(Bill bill) async {
    try {
      await ref
          .read(documentPdfStorageServiceProvider)
          .openDocumentFolder(
            kind: PdfDocumentKind.bill,
            financialYear: bill.financialYear,
            documentNumber: bill.documentNumber,
          );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the Bills folder: $error')),
      );
    }
  }

  Future<void> _cancel(Bill bill) async {
    var reason = '';
    final value = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Cancel Bill ${bill.documentNumber}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Challan ${bill.documentNumber} is linked. Both the Challan '
                'and Bill will be cancelled. Their document numbers and '
                'history will be preserved. This action cannot be undone.',
              ),
              const SizedBox(height: SpeedySpacing.md),
              TextField(
                onChanged: (value) => setDialogState(() => reason = value),
                maxLength: 180,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Cancellation reason',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Keep Documents'),
            ),
            FilledButton(
              onPressed: reason.trim().isEmpty
                  ? null
                  : () => Navigator.pop(context, reason.trim()),
              child: const Text('Cancel Both'),
            ),
          ],
        ),
      ),
    );
    if (value == null) return;
    setState(() => _working = true);
    try {
      final outcome = await ref
          .read(billApplicationServiceProvider)
          .cancel(bill.id, reason: value);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome.pdfGenerated
                ? 'Cancellation saved successfully.'
                : 'Cancellation was saved, but a cancelled PDF needs retry.',
          ),
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cancellation was not saved. The documents remain unchanged; '
            'please retry.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _reload();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 0,
      title: 'Bill Details',
      child: FutureBuilder<Bill?>(
        future: _bill,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading Bill details\u2026',
            );
          }
          final bill = snapshot.data;
          if (bill == null) {
            return const SpeedyErrorState(
              title: 'Bill unavailable',
              message: 'The requested Bill could not be found.',
              actionLabel: null,
            );
          }
          return _content(context, bill);
        },
      ),
    );
  }

  Widget _content(BuildContext context, Bill bill) {
    final calculation = bill.calculation;
    final hasCurrentPdf = _canonicalPdfExists;
    final taxErrors = const BillValidationService().validatePersistedTaxPolicy(
      bill,
    );
    final taxSupported = taxErrors.isEmpty;
    return DesktopBreadcrumbOverride(
      segments: ['Transactions', 'Bill ${bill.documentNumber}'],
      child: SingleChildScrollView(
        child: SpeedyResponsiveContainer(
          maxWidth: SpeedyLayout.contentWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SpeedyPageHeader(
                title: 'Bill ${bill.documentNumber}',
                subtitle:
                    'FY ${bill.financialYear} \u00b7 ${bill.party.partyName}',
                actions: [_statusChip(bill)],
              ),
              const SizedBox(height: SpeedySpacing.md),
              _actions(context, bill, hasCurrentPdf, taxSupported),
              if (!bill.isDraft &&
                  !hasCurrentPdf &&
                  bill.status != BillStatus.cancelled) ...[
                const SizedBox(height: SpeedySpacing.md),
                SpeedyInlineFeedback(
                  key: const Key('bill-pdf-unavailable'),
                  title: 'PDF unavailable for the current revision.',
                  message:
                      'Open and print actions remain unavailable until regeneration succeeds.',
                  tone: SpeedyFeedbackTone.error,
                  actionLabel: 'Regenerate',
                  onAction: _working ? null : _regenerate,
                ),
              ],
              if (!taxSupported) ...[
                const SizedBox(height: SpeedySpacing.md),
                SpeedyInlineFeedback(
                  title: 'Unsupported tax data',
                  message: taxErrors.values.join(' '),
                  tone: SpeedyFeedbackTone.error,
                ),
              ],
              const SizedBox(height: SpeedySpacing.lg),
              _overview(context, bill),
              const SizedBox(height: SpeedySpacing.md),
              SurfacePanel(
                child: _BillValue(
                  label: 'Bill Remark',
                  value: bill.remark?.trim().isNotEmpty == true
                      ? bill.remark!
                      : '\u2014',
                ),
              ),
              if (bill.cancellationReason case final reason?) ...[
                const SizedBox(height: SpeedySpacing.md),
                SpeedyInlineFeedback(
                  title: 'Cancellation reason',
                  message: reason,
                  tone: SpeedyFeedbackTone.error,
                ),
              ],
              const SizedBox(height: SpeedySpacing.lg),
              if (taxSupported && calculation != null)
                _calculationSummary(context, bill, calculation)
              else if (bill.isDraft)
                const SpeedyInlineFeedback(
                  title: 'Calculation pending',
                  message: 'Enter a Rate and finalise the Bill to save totals.',
                  tone: SpeedyFeedbackTone.info,
                ),
              const SizedBox(height: SpeedySpacing.lg),
              _revisionTimeline(bill),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(
    BuildContext context,
    Bill bill,
    bool hasCurrentPdf,
    bool taxSupported,
  ) {
    if (bill.status == BillStatus.cancelled) {
      return SpeedyCancelledStatusPanel(
        title: 'CHALLAN ${bill.documentNumber} + BILL ${bill.documentNumber}',
        message: 'Both linked documents have been cancelled.',
        cancelledOnLabel:
            'Cancelled on ${DateFormat('dd MMM yyyy').format(bill.updatedAt.toLocal())}',
        onViewHistory: _working
            ? null
            : () => context.push('/history/transactions/${bill.challanId}'),
        onOpenPdf: !_working && hasCurrentPdf ? () => _openPdf(bill) : null,
        onPrintPdf: !_working && hasCurrentPdf && taxSupported
            ? () => _print(bill)
            : null,
        onRetryPdf: !hasCurrentPdf ? (_working ? null : _regenerate) : null,
      );
    }
    return Wrap(
      spacing: SpeedySpacing.xs,
      runSpacing: SpeedySpacing.xs,
      children: [
        if (bill.canEdit)
          FilledButton.icon(
            onPressed: () => _edit(bill),
            icon: const Icon(Icons.edit_outlined),
            label: Text(bill.isDraft ? 'Resume Draft' : 'Edit Bill'),
          ),
        OutlinedButton.icon(
          key: const Key('bill-view-challan-action'),
          onPressed: () =>
              context.pushReplacement('/challans/${bill.challanId}'),
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('View Challan'),
        ),
        if (!bill.isDraft && hasCurrentPdf)
          _BillDocumentOutputGroup(
            onOpen: _working ? null : () => _openPdf(bill),
            onOpenFolder: _working ? null : () => _openFolder(bill),
            onPrint: _working || !taxSupported ? null : () => _print(bill),
          ),
        if (!bill.isDraft && hasCurrentPdf)
          TextButton.icon(
            onPressed: !_working && taxSupported ? _regenerate : null,
            icon: const Icon(Icons.refresh_outlined, size: 18),
            label: const Text('Regenerate PDF'),
          ),
        if (bill.canCancel)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _cancel(bill),
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Cancel Bill'),
          ),
      ],
    );
  }

  Widget _overview(BuildContext context, Bill bill) {
    final values = <({String label, String value})>[
      (label: 'Party', value: bill.party.partyName),
      (label: 'Broker', value: bill.broker.brokerName ?? 'Direct / No Broker'),
      (label: 'Quality', value: bill.quality.qualityName),
      (label: 'Bill Date', value: _date(bill.billDate)),
      (label: 'Supply Date', value: _date(bill.supplyDate)),
      (label: 'Due Days', value: '${bill.dueDays} days'),
      (label: 'Due Date \u00b7 Calculated', value: _date(bill.dueDate)),
      (
        label: 'Place of Supply',
        value: '${bill.placeOfSupplyState} (${bill.placeOfSupplyStateCode})',
      ),
      (
        label: 'Rate',
        value: bill.rate == null ? '\u2014' : 'Rs. ${bill.rate!.formatted}',
      ),
    ];
    return SurfacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bill overview', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: SpeedySpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  constraints.maxWidth < SpeedyLayout.compactBreakpoint
                  ? constraints.maxWidth
                  : (constraints.maxWidth - SpeedySpacing.md) / 2;
              return Wrap(
                spacing: SpeedySpacing.md,
                runSpacing: SpeedySpacing.md,
                children: [
                  for (final value in values)
                    SizedBox(
                      width: width,
                      child: _BillValue(label: value.label, value: value.value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _calculationSummary(
    BuildContext context,
    Bill bill,
    BillCalculation calculation,
  ) {
    final values = <({String label, String value, bool strong})>[
      (label: 'Total Taka', value: '${bill.totalTaka}', strong: false),
      (label: 'Total Metres', value: bill.totalMetresFormatted, strong: false),
      (label: 'Rate', value: 'Rs. ${bill.rate!.formatted}', strong: false),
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
                  child: _CalculationValue(
                    label: value.label,
                    value: value.value,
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

  Widget _revisionTimeline(Bill bill) {
    return SpeedySection(
      title: 'Bill revision timeline',
      subtitle: 'Saved current-document events. Full history follows in B8.',
      child: FutureBuilder<List<BillRevision>>(
        future: _revisions,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SpeedyLoadingState(
              message: 'Loading revision history\u2026',
            );
          }
          final revisions = snapshot.data ?? const [];
          if (revisions.isEmpty) {
            return const Text('No revision history is available.');
          }
          return Column(
            children: [
              for (var index = 0; index < revisions.length; index++) ...[
                if (index > 0) const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: Text(
                    'Revision ${revisions[index].revisionNumber} \u00b7 '
                    '${revisions[index].eventType.replaceAll('_', ' ')}',
                  ),
                  subtitle: Text(_dateTime(revisions[index].createdAt)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _statusChip(Bill bill) => switch (bill.status) {
    BillStatus.draft => const SpeedyStatusChip(
      label: 'Draft',
      kind: SpeedyStatusKind.info,
    ),
    BillStatus.finalised => const SpeedyStatusChip(
      label: 'Finalised',
      kind: SpeedyStatusKind.success,
    ),
    BillStatus.cancelled => const SpeedyStatusChip(
      label: 'Cancelled',
      kind: SpeedyStatusKind.error,
    ),
  };

  String _date(DateTime date) => DateFormat('dd MMM yyyy').format(date);
  String _dateTime(DateTime date) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
}

class _BillValue extends StatelessWidget {
  const _BillValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: SpeedySpacing.xxs),
        SelectableText(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: SpeedyTypography.semiBold,
          ),
        ),
      ],
    );
  }
}

class _CalculationValue extends StatelessWidget {
  const _CalculationValue({
    required this.label,
    required this.value,
    required this.strong,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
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
